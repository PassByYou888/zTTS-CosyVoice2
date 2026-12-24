program _1614_ZTTS_CosyVoice2_Diag;
{ _1614_ZTTS_CosyVoice2_Diag - zTTS-CosyVoice2 Diagnostics (Lazarus + FPC + LCL).
  UI is defined in the paired .lfm design file; this program only boots it.
  Command line: --auto  --endpoint=ipc:tts  --shot=<png path> }
{$mode objfpc}{$H+}
{$CODEPAGE UTF8}

uses
  {$IFDEF UNIX}
  cthreads,
  {$ENDIF}
  SysUtils, Interfaces, Forms, ZTTSDiag.Form;

var
  ZTTSDiagForm: TZTTSDiagForm;
begin
  RequireDerivedFormResource := True;
  Application.Scaled := True;
  Application.Initialize;
  Application.Title := 'zTTS-CosyVoice2 Diagnostics';
  Application.CreateForm(TZTTSDiagForm, ZTTSDiagForm);
  Application.Run;
  ExitCode := GDemoExitCode;
end.