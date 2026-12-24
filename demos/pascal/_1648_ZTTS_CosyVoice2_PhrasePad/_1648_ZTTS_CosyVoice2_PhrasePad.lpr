program _1648_ZTTS_CosyVoice2_PhrasePad;
{ _1648_ZTTS_CosyVoice2_PhrasePad - zTTS-CosyVoice2 PhrasePad (Lazarus + FPC + LCL).
  UI is defined in the paired .lfm design file; this program only boots it.
  Command line: --auto  --endpoint=ipc:tts  --shot=<png path> }
{$mode objfpc}{$H+}
{$CODEPAGE UTF8}

uses
  {$IFDEF UNIX}
  cthreads,
  {$ENDIF}
  SysUtils, Interfaces, Forms, ZTTSPhrasePad.Form;

var
  ZTTSPhrasePadForm: TZTTSPhrasePadForm;
begin
  RequireDerivedFormResource := True;
  Application.Scaled := True;
  Application.Initialize;
  Application.Title := 'CosyVoice CloneLab - Dubbing Phraseboard';
  Application.CreateForm(TZTTSPhrasePadForm, ZTTSPhrasePadForm);
  Application.Run;
  ExitCode := GDemoExitCode;
end.