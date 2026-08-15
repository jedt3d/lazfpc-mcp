unit mcputils.pathconfig;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

const
  DefaultWorkspaceRootUnix = '/Users/worajedt/Lazarus';
  DefaultWorkspaceRootWindows = 'C:\Lazarus';
  DefaultFPCVersion = '3.2.2';

function GetWorkspaceRoot: string;
function GetFPCPath: string;
function GetFPCVersion: string;
function GetLazBuildPath: string;
function GetFPCBinDir: string;
function BuildFPCPath: string;
function GetEnvironmentPath: string;
function GetFPCSourceRoot: string;
function GetExeExtension: string;

implementation

{$IFNDEF WINDOWS}
uses
  Process;
{$ENDIF}

function GetExeExtension: string;
begin
{$IFDEF WINDOWS}
  Result := '.exe';
{$ELSE}
  Result := '';
{$ENDIF}
end;

function GetWorkspaceRoot: string;
begin
  Result := GetEnvironmentVariable('LAZFPCMCP_WORKSPACE_ROOT');
  if Result <> '' then
    Exit;
{$IFDEF WINDOWS}
  Result := DefaultWorkspaceRootWindows;
{$ELSE}
  Result := DefaultWorkspaceRootUnix;
{$ENDIF}
end;

function GetFPCBinDir: string;
begin
  Result := GetEnvironmentVariable('FPC_BIN_DIR');
  if Result <> '' then
    Exit;
{$IFDEF WINDOWS}
  Result := GetWorkspaceRoot + '\fpc\' + GetFPCVersion + '\bin\i386-win32';
{$ELSE}
  Result := GetWorkspaceRoot + '/fpc/bin';
{$ENDIF}
end;

function GetFPCPath: string;
begin
  Result := IncludeTrailingPathDelimiter(GetFPCBinDir) + 'fpc' + GetExeExtension;
end;

function GetLazBuildPath: string;
begin
  Result := GetEnvironmentVariable('LAZBUILD_PATH');
  if Result <> '' then
    Exit;
{$IFDEF WINDOWS}
  Result := GetWorkspaceRoot + '\lazbuild' + GetExeExtension;
{$ELSE}
  Result := GetWorkspaceRoot + '/lazarus/lazbuild';
{$ENDIF}
end;

function GetFPCVersion: string;
{$IFNDEF WINDOWS}
var
  lProc: TProcess;
  lStream: TMemoryStream;
  lBuf: string;
  lLine: string;
  lPos: Integer;
{$ENDIF}
begin
  Result := GetEnvironmentVariable('FPC_VERSION');
  if Result <> '' then
    Exit;
{$IFDEF WINDOWS}
  Result := DefaultFPCVersion;
{$ELSE}
  Result := DefaultFPCVersion;
  lProc := TProcess.Create(nil);
  lStream := TMemoryStream.Create;
  try
    lProc.Executable := GetFPCPath;
    lProc.Parameters.Add('-iV');
    lProc.Options := [poUsePipes, poNoConsole, poWaitOnExit];
    try
      lProc.Execute;
    except
      on E: Exception do
        Exit;
    end;
    while lProc.Output.NumBytesAvailable > 0 do
    begin
      SetLength(lBuf, lProc.Output.NumBytesAvailable);
      lProc.Output.Read(lBuf[1], Length(lBuf));
      lStream.Write(lBuf[1], Length(lBuf));
    end;
    if lStream.Size > 0 then
    begin
      SetLength(lLine, lStream.Size);
      lStream.Position := 0;
      lStream.Read(lLine[1], lStream.Size);
      lLine := Trim(lLine);
      lPos := Pos(#10, lLine);
      if lPos > 0 then
        lLine := Trim(Copy(lLine, 1, lPos - 1));
      if lLine <> '' then
        Result := lLine;
    end;
  finally
    lStream.Free;
    lProc.Free;
  end;
{$ENDIF}
end;

function BuildFPCPath: string;
begin
{$IFDEF WINDOWS}
  Result := GetWorkspaceRoot + '\fpc\' + GetFPCVersion + '\lib\fpc\' + GetFPCVersion;
{$ELSE}
  Result := GetWorkspaceRoot + '/fpc/lib/fpc/' + GetFPCVersion;
{$ENDIF}
end;

function GetFPCSourceRoot: string;
begin
  Result := GetEnvironmentVariable('FPC_SOURCE_DIR');
  if Result <> '' then
    Exit;
{$IFDEF WINDOWS}
  Result := GetWorkspaceRoot + '\fpc\' + GetFPCVersion + '\source';
{$ELSE}
  Result := GetWorkspaceRoot + '/fpc-src';
{$ENDIF}
end;

function GetEnvironmentPath: string;
const
{$IFDEF WINDOWS}
  Separator = ';';
{$ELSE}
  Separator = ':';
{$ENDIF}
begin
  Result := GetFPCBinDir + Separator + BuildFPCPath + Separator + GetEnvironmentVariable('PATH');
end;

end.