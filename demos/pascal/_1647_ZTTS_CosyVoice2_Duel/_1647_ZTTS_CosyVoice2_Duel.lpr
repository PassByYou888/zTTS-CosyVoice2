program _1647_ZTTS_CosyVoice2_Duel;
{ _1647_ZTTS_CosyVoice2_Duel - zTTS-CosyVoice2 Duel (Lazarus + FPC + LCL).
  UI is defined in the paired .lfm design file; this program only boots it.
  Command line: --auto  --endpoint=ipc:tts  --shot=<png path> }
{$mode objfpc}{$H+}
{$CODEPAGE UTF8}

uses
  {$IFDEF UNIX}
  cthreads,
  {$ENDIF}
  SysUtils, Interfaces, Forms, ZTTSDuel.Form;

var
  ZTTSDuelForm: TZTTSDuelForm;
begin
  RequireDerivedFormResource := True;
  Application.Scaled := True;
  Application.Initialize;
  Application.Title := 'CosyVoice CloneLab - Clone Duel';
  Application.CreateForm(TZTTSDuelForm, ZTTSDuelForm);
  Application.Run;
  ExitCode := GDemoExitCode;
end.