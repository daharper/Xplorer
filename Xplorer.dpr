program Xplorer;

uses
  Vcl.Forms,
  Forms.Main in 'Forms\Forms.Main.pas' {MainForm},
  Aptus.Collections.Core in 'Aptus\Aptus.Collections.Core.pas',
  Aptus.Conversions in 'Aptus\Aptus.Conversions.pas',
  Aptus.Core in 'Aptus\Aptus.Core.pas',
  Aptus.Dynamic in 'Aptus\Aptus.Dynamic.pas',
  Aptus.Reflection in 'Aptus\Aptus.Reflection.pas',
  Aptus.Text in 'Aptus\Aptus.Text.pas',
  Aptus.Xml in 'Aptus\Aptus.Xml.pas',
  Vcl.Themes,
  Vcl.Styles,
  Models.Xplorer in 'Models\Models.Xplorer.pas';

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.Title := 'Xplorer';
  TStyleManager.TrySetStyle('Windows11 Impressive Dark SE');
  Application.CreateForm(TMainForm, MainForm);
  Application.Run;
end.
