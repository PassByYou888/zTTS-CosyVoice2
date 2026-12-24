unit ZTTSPhrasePad.Form;
{ ============================================================================
  zTTS-CosyVoice2 Phrase Palette - phrase tiles that append script text,
  then synthesize the current paragraph over the shared LingoFuse endpoint.
  ============================================================================ }
{$mode objfpc}{$H+}
{$CODEPAGE UTF8}

interface

uses
  SysUtils, Classes, Controls, Forms, StdCtrls, ExtCtrls, ComCtrls, Graphics,
  Z.Core, Z.PascalStrings, Z.UPascalStrings,
  TTS.Types, TTS.Client, TTS.Service.Manager, TTSDemo.Kit, TTSGui.Core, TTSGui.Theme;

var
  GDemoExitCode: Integer = 1;

type
  TZTTSPhrasePadForm = class(TForm)
    PnlHeader: TPanel;
    PaintBoxHeader: TPaintBox;
    LblTitle: TLabel;
    LblBadge: TLabel;
    LblPurpose: TLabel;
    PnlMain: TPanel;
    PnlLeft: TPanel;
    LblPadCap: TLabel;
    BtnPhrase1: TButton;
    BtnPhrase2: TButton;
    BtnPhrase3: TButton;
    BtnPhrase4: TButton;
    BtnPhrase5: TButton;
    BtnPhrase6: TButton;
    BtnClear: TButton;
    LblPadTip: TLabel;
    PnlRight: TPanel;
    LblTextCap: TLabel;
    MemoText: TMemo;
    LblVoiceCap: TLabel;
    CmbVoice: TComboBox;
    LblSpeedCap: TLabel;
    LblSpeedVal: TLabel;
    TrkSpeed: TTrackBar;
    BtnSpeak: TButton;
    BtnPlay: TButton;
    BtnFolder: TButton;
    ProgressBusy: TProgressBar;
    LblStatus: TLabel;
    LblResultCap: TLabel;
    MemoResult: TMemo;
    TimerPoll: TTimer;
  private
    FEndpoint: string;
    FManager: TTTSServiceManager;
    FInfo: TTTSServiceInfo;
    FVoices: TTTSVoiceList;
    FVoiceIds: TStringList;
    FWorker: TTTSOneShotThread;
    FServiceReady: Boolean;
    FServiceMsg: string;
    FInitDone: Boolean;
    FBusy: Boolean;
    FAuto: Boolean;
    FAutoPhase: Integer;
    FAutoTicks: Integer;
    FLastResult: TTTSSynthResult;
    FLastPath: string;
    FLastText: string;
    FLastVoice: string;
    FLog: string;
    FShotPath: string;
    FExitCode: Integer;
    FPassed: Integer;
    FTotal: Integer;
    published
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure FormDestroy(Sender: TObject);
    procedure TimerPollTimer(Sender: TObject);
    procedure PaintBoxHeaderPaint(Sender: TObject);
    procedure BtnPhraseClick(Sender: TObject);
    procedure BtnClearClick(Sender: TObject);
    procedure BtnSpeakClick(Sender: TObject);
    procedure BtnPlayClick(Sender: TObject);
    procedure BtnFolderClick(Sender: TObject);
    procedure TrkSpeedChange(Sender: TObject);
    private
    procedure InitService;
    procedure FillVoices(C: TTTSClient);
    procedure AppendPhrase(Idx: Integer);
    procedure StartSynth(const AOutPath: string);
    procedure PollWorker;
    procedure FinishAuto;
    function CurrentVoiceId: string;
    function CurrentSpeed: Double;
    function CurrentVoiceLabel: string;
    procedure AddLog(const S: string);
    procedure SetStatus(const S: string; AOk: Boolean);
  public
  end;

implementation

{$R *.lfm}

const
  CEngineId = 'cosyvoice2';
  CEngineTitle = 'CosyVoice2';
  CRepoName = 'zTTS-CosyVoice2';
  CEngineShort = 'CosyVoice2';
  CPhraseTexts: array[0..5] of string = (
      'This is the CloneLab calibration line.',
      'Hello and welcome to CloneLab.',
      '欢迎来到声音克隆实验室。',
      'The story begins in a quiet room.',
      'Create voices that feel truly alive.',
      'Thank you for listening.');

procedure TZTTSPhrasePadForm.FormCreate(Sender: TObject);
begin
  FEndpoint := CmdValue('endpoint', TTS_DEFAULT_ENDPOINT);
  FAuto := HasCmd('auto');
  FShotPath := CmdValue('shot', '');
  FExitCode := 1;
  FInitDone := False;
  FBusy := False;
  FServiceReady := False;
  FLastResult.Ok := False;
  FVoiceIds := TStringList.Create;
  FLog := '';
  MemoText.Clear;
  MemoResult.Clear;
  CmbVoice.Items.Add('Automatic default voice');
  CmbVoice.ItemIndex := 0;
  LblSpeedVal.Caption := '1.00x';
end;

procedure TZTTSPhrasePadForm.FormShow(Sender: TObject);
begin
  if not FInitDone then TimerPoll.Enabled := True;
end;

procedure TZTTSPhrasePadForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  if FWorker <> nil then
    begin
      FWorker.Terminate;
      FWorker.WaitFor;
      FreeAndNil(FWorker);
    end;
  GDemoExitCode := FExitCode;
end;

procedure TZTTSPhrasePadForm.FormDestroy(Sender: TObject);
begin
  if FWorker <> nil then FreeAndNil(FWorker);
  if FVoiceIds <> nil then FreeAndNil(FVoiceIds);
  if FManager <> nil then
    begin
      DisposeObject(FManager);
      FManager := nil;
    end;
end;

procedure TZTTSPhrasePadForm.PaintBoxHeaderPaint(Sender: TObject);
begin
  PaintTSHeader(PaintBoxHeader, C32(16, 27, 51), C32(30, 27, 75), C32(34, 211, 238), 2);
end;

procedure TZTTSPhrasePadForm.AddLog(const S: string);
var
  line: string;
begin
  line := FormatDateTime('hh:nn:ss', Now) + '  ' + S;
  FLog := FLog + line + #13#10;
end;

procedure TZTTSPhrasePadForm.SetStatus(const S: string; AOk: Boolean);
begin
  LblStatus.Caption := S;
  if AOk then LblStatus.Font.Color := C32(22, 163, 74)
  else LblStatus.Font.Color := C32(220, 38, 38);
  AddLog(S);
end;

function TZTTSPhrasePadForm.CurrentSpeed: Double;
begin
  Result := TrkSpeed.Position / 100.0;
end;

function TZTTSPhrasePadForm.CurrentVoiceId: string;
begin
  Result := '';
  if (CmbVoice.ItemIndex >= 0) and (CmbVoice.ItemIndex < FVoiceIds.Count) then
    Result := FVoiceIds[CmbVoice.ItemIndex];
end;

function TZTTSPhrasePadForm.CurrentVoiceLabel: string;
begin
  if CmbVoice.ItemIndex >= 0 then Result := CmbVoice.Items[CmbVoice.ItemIndex]
  else Result := 'Automatic default voice';
end;

procedure TZTTSPhrasePadForm.AppendPhrase(Idx: Integer);
begin
  if (Idx < 0) or (Idx > High(CPhraseTexts)) then Exit;
  if Trim(MemoText.Text) <> '' then
    MemoText.Text := Trim(MemoText.Text) + ' ' + CPhraseTexts[Idx]
  else
    MemoText.Text := CPhraseTexts[Idx];
  LblStatus.Font.Color := 15788258;
  LblStatus.Caption := '已拼接词块 ' + IntToStr(Idx + 1) + '，当前 ' +
    IntToStr(Length(Trim(MemoText.Text))) + ' 字符。';
end;

procedure TZTTSPhrasePadForm.FillVoices(C: TTTSClient);
var
  i, defaultIdx: Integer;
begin
  FVoices := C.ListVoices(CEngineId);
  CmbVoice.Items.Clear;
  FVoiceIds.Clear;
  defaultIdx := 0;
  if FVoices.Ok and (FVoices.Count > 0) then
    begin
      for i := 0 to FVoices.Count - 1 do
        begin
          CmbVoice.Items.Add(string(FVoices.Voices[i].Name.Text) + ' (' + string(FVoices.Voices[i].Id.Text) + ')');
          FVoiceIds.Add(string(FVoices.Voices[i].Id.Text));
          if FVoices.Voices[i].Id = FVoices.DefaultVoice then defaultIdx := i;
        end;
      CmbVoice.ItemIndex := defaultIdx;
    end
  else
    begin
      CmbVoice.Items.Add('Automatic default voice');
      FVoiceIds.Add('');
      CmbVoice.ItemIndex := 0;
    end;
end;

procedure TZTTSPhrasePadForm.InitService;
var
  C: TTTSClient;
begin
  LblStatus.Caption := '正在查找或启动 ' + CRepoName + ' 服务...';
  LblStatus.Font.Color := 15788258;
  if not TTSEnsureService(GuiExeDir, FEndpoint, FManager, FServiceMsg) then
    begin
      FServiceReady := False;
      SetStatus('服务未就绪：' + FServiceMsg, False);
      Exit;
    end;
  C := TTTSClient.Create(FEndpoint, TTS_SERVICE_APP_NAME);
  try
    try
      if not C.Connect then
        begin
          FServiceReady := False;
          SetStatus('连接失败：' + string(C.LastError.Text), False);
          Exit;
        end;
      try
        FInfo := TTSServiceHealth(C);
        if not FInfo.Ok then FInfo := C.Info;
        if not FInfo.Ok then
          begin
            FServiceReady := False;
            SetStatus('服务信息读取失败：' + string(FInfo.ErrorMessage.Text), False);
            Exit;
          end;
        FillVoices(C);
        try
          TTSClientBye(C, 'phrasepad init', TTS_TIMEOUT_FAST_MS);
        except
        end;
        FServiceReady := True;
        ProgressBusy.Position := 100;
        SetStatus('服务已就绪：' + FServiceMsg, True);
        AddLog('service ' + string(FInfo.Summary.Text));
      finally
        C.Disconnect;
      end;
    except
      on e: Exception do
        begin
          FServiceReady := False;
          SetStatus('初始化异常：' + e.Message, False);
        end;
    end;
  finally
    C.Free;
  end;
end;

procedure TZTTSPhrasePadForm.StartSynth(const AOutPath: string);
begin
  if FBusy or (FWorker <> nil) then Exit;
  if not FServiceReady then
    begin
      SetStatus('服务尚未就绪，无法合成。', False);
      Exit;
    end;
  if Trim(MemoText.Text) = '' then
    begin
      SetStatus('请先点击左侧词块，或直接输入要合成的文本。', False);
      Exit;
    end;
  FBusy := True;
  BtnSpeak.Enabled := False;
  ProgressBusy.Position := 15;
  FLastText := Trim(MemoText.Text);
  FLastVoice := CurrentVoiceId;
  FWorker := TTTSOneShotThread.Create(True);
  FWorker.Endpoint := FEndpoint;
  FWorker.Engine := CEngineId;
  FWorker.Voice := FLastVoice;
  FWorker.Speed := CurrentSpeed;
  FWorker.Text := TPascalString(FLastText);
  FWorker.OutPath := AOutPath;
  FWorker.Start;
  SetStatus('正在合成拼接段落，请稍候...', True);
  TimerPoll.Enabled := True;
end;

procedure TZTTSPhrasePadForm.PollWorker;
var
  w: TTTSOneShotThread;
begin
  if FWorker = nil then Exit;
  if not FWorker.Done then Exit;
  w := FWorker;
  FWorker := nil;
  FLastResult := w.Result;
  FLastPath := string(w.Result.AudioPath.Text);
  if w.Msg <> '' then AddLog('worker: ' + w.Msg);
  w.Free;
  FBusy := False;
  BtnSpeak.Enabled := True;
  ProgressBusy.Position := 100;
  if FLastResult.Ok then
    begin
      FPassed := 1;
      SetStatus('合成完成：' + FormatFloat('0.00', FLastResult.DurationS) + ' s。', True);
      MemoResult.Text :=
        '状态: 成功' + #13#10 +
        '引擎: ' + string(FLastResult.Engine.Text) + #13#10 +
        '音色: ' + string(FLastResult.Voice.Text) + #13#10 +
        '字数: ' + IntToStr(FLastResult.TextChars) + #13#10 +
        '时长: ' + FormatFloat('0.00', FLastResult.DurationS) + ' s' + #13#10 +
        '合成耗时: ' + FormatFloat('0.00', FLastResult.SynthS) + ' s  RTF=' + FormatFloat('0.00', FLastResult.Rtf) + #13#10 +
        '文件: ' + ExtractFileName(FLastPath) + ' (' + IntToStr(FLastResult.FileBytes) + ' B)';
    end
  else
    begin
      FPassed := 0;
      SetStatus('合成失败：' + w.Msg, False);
      MemoResult.Text := '状态: 失败' + #13#10 + w.Msg;
    end;
  FTotal := 1;
  if FAuto then
    begin
      FAutoPhase := 3;
      FAutoTicks := 0;
    end
  else if not FBusy then
    TimerPoll.Enabled := False;
end;

procedure TZTTSPhrasePadForm.FinishAuto;
var
  shot, detail, extra, resFile, logFile, detailText: string;
  shotOk: Boolean;
begin
  if FAutoPhase = 9 then Exit;
  FAutoPhase := 9;
  TimerPoll.Enabled := False;
  shot := FShotPath;
  if shot = '' then shot := TTSSideFile('_screen.png');
  shotOk := TTSCaptureForm(Self, shot, detail);
  AddLog('screenshot=' + BoolWord(shotOk) + ' ' + ExtractFileName(shot) + ' ' + detail);
  resFile := TTSSideFile('_result.json');
  logFile := TTSSideFile('_run.log');
  if FLastResult.Ok then
    detailText := Format('duration=%.3f s, rtf=%.3f, file=%d B',
      [FLastResult.DurationS, FLastResult.Rtf, FLastResult.FileBytes])
  else
    detailText := string(FLastResult.ErrorCode.Text) + ': ' + string(FLastResult.ErrorMessage.Text);
  extra := '{"checks":[' +
    '{"name":"service_ready","ok":' + BoolJson(FServiceReady) + ',"detail":"' + JsonEsc(FServiceMsg) + '"},' +
    '{"name":"phrases_joined","ok":' + BoolJson(Pos(CPhraseTexts[1], FLastText) > 0) + ',"detail":"' + JsonEsc(ClipText(FLastText, 90)) + '"},' +
    '{"name":"synthesis","ok":' + BoolJson(FLastResult.Ok) + ',"detail":"' + JsonEsc(detailText) + '"}' +
    ']}';
  WriteRunLog(logFile, FLog);
  SaveGuiResult(resFile, 'phrasepad', CEngineId, CEngineTitle, FServiceReady, FServiceMsg,
    FLastVoice, FLastText, FLastPath, extra, FLog, shot, FLastResult, FPassed, FTotal);
  if (FPassed >= FTotal) and (FTotal > 0) then FExitCode := 0 else FExitCode := 1;
  Close;
end;

procedure TZTTSPhrasePadForm.TimerPollTimer(Sender: TObject);
begin
  if not FInitDone then
    begin
      FInitDone := True;
      InitService;
      if FAuto then
        begin
          FAutoPhase := 1;
          FAutoTicks := 0;
        end
      else
        begin
          TimerPoll.Enabled := False;
          Exit;
        end;
    end;
  if FWorker <> nil then
    begin
      PollWorker;
      if FWorker <> nil then Exit;
    end;
  if not FAuto then
    begin
      if not FBusy then TimerPoll.Enabled := False;
      Exit;
    end;
  Inc(FAutoTicks);
  case FAutoPhase of
    1:
      if FAutoTicks >= 8 then
        begin
          FAutoTicks := 0;
          FAutoPhase := 2;
          MemoText.Clear;
          AppendPhrase(0);
          AppendPhrase(1);
          if FServiceReady then
            StartSynth(TTSSideFile('_phrasepad_auto.wav'))
          else
            begin
              FTotal := 1;
              FPassed := 0;
              AddLog('auto: service not ready, skip synthesis');
              FAutoPhase := 3;
            end;
        end;
    2:
      ;
    3:
      if FAutoTicks >= 12 then FinishAuto;
  end;
end;

procedure TZTTSPhrasePadForm.BtnPhraseClick(Sender: TObject);
begin
  if Sender is TButton then
    AppendPhrase((Sender as TButton).Tag - 1);
end;

procedure TZTTSPhrasePadForm.BtnClearClick(Sender: TObject);
begin
  MemoText.Clear;
  LblStatus.Font.Color := 15788258;
  LblStatus.Caption := '编辑区已清空，点击词块重新开始。';
end;

procedure TZTTSPhrasePadForm.BtnSpeakClick(Sender: TObject);
begin
  StartSynth('');
end;

procedure TZTTSPhrasePadForm.BtnPlayClick(Sender: TObject);
begin
  if FLastPath = '' then SetStatus('还没有可播放的 WAV。', False)
  else if PlayWav(FLastPath) then AddLog('playing ' + ExtractFileName(FLastPath))
  else SetStatus('播放失败：' + ExtractFileName(FLastPath), False);
end;

procedure TZTTSPhrasePadForm.BtnFolderClick(Sender: TObject);
begin
  if FLastPath <> '' then OpenFolder(ExtractFileDir(FLastPath))
  else if FInfo.Ok and (FInfo.OutDir.Text <> '') then OpenFolder(string(FInfo.OutDir.Text))
  else OpenFolder(GuiExeDir);
end;

procedure TZTTSPhrasePadForm.TrkSpeedChange(Sender: TObject);
begin
  LblSpeedVal.Caption := FormatFloat('0.00', TrkSpeed.Position / 100.0) + 'x';
end;

end.