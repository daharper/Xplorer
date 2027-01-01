unit Utils.HtRenderer;

interface

uses
  htMarkdownPanel;

type
  /// <summary>
  ///  Renders to the HtMarkdownPanel.
  /// </summary>
  THtPanelRenderer = class
  private
    fPanel: THtMarkdownPanel;
  public
    constructor Create(const aPanel: THtMarkdownPanel);
    destructor Destroy; override;

    procedure BeginUpdate;
    procedure EndUpdate;

    procedure ClearDisplay;

    procedure DisplayXml(const aXml: string);
    procedure DisplayDelphi(const aCode: string);
    procedure DisplayTitle(const aText: string);
    procedure DisplayText(const aText: string);
    procedure DisplayBreak;

    procedure StartTable(const aHeadings: array of string);
    procedure AddRow(const aColumns: array of string);
    procedure EndTable;
  end;

implementation

uses
  System.SysUtils,
  htsyntax,
  Aptus.Xml;

{ THtPanelRenderer }

{----------------------------------------------------------------------------------------------------------------------}
procedure THtPanelRenderer.BeginUpdate;
begin
  fPanel.HTML.BeginUpdate;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure THtPanelRenderer.EndUpdate;
begin
  fPanel.HTML.EndUpdate;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure THtPanelRenderer.ClearDisplay;
begin
  fPanel.HTML.Clear;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure THtPanelRenderer.DisplayTitle(const aText: string);
begin
  var text := '<h2>' + aText + '</h2>';

  fPanel.HTML.Add(text);
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure THtPanelRenderer.DisplayText(const aText: string);
begin
  var text := '<p>' + aText + '</p>';

  fPanel.HTML.Add(text);
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure THtPanelRenderer.DisplayXml(const aXml: string);
begin
  // HCL renders CRLF as two line breaks within preformatted content.
  var xml := StringReplace(aXml, #13#10, #10, [rfReplaceAll]);

  //xml := ;

//  var html := '<pre><code class="language-html">' + xml + '</code></pre><br>';

 // var html := THtHTMLHighlight.Convert(xml);

  var html :=  '<pre><code class="language-xml">' + TXml.EscapeText(xml)  + '</code></pre><br>';

  fPanel.HTML.Add(html);
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure THtPanelRenderer.DisplayDelphi(const aCode: string);
begin
  var html := THtPascalHighlight.Convert(aCode);

  html := StringReplace(html, #13#10, #10, [rfReplaceAll]);

  // Prevent blank lines from disrupting preformatted HTML rendering.
  html := StringReplace(html, #10#10, #10'&nbsp;'#10, [rfReplaceAll]);

  fPanel.HTML.Add(html);
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure THtPanelRenderer.DisplayBreak;
begin
  fPanel.HTML.Add('<br>');
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure THtPanelRenderer.StartTable(const aHeadings: array of string);
begin
  fPanel.HTML.Add('<table>');
  fPanel.HTML.Add('<thead>');
  fPanel.HTML.Add('<tr>');

  for var heading in aHeadings do
    fPanel.HTML.Add('<th>' + heading + '</th>');

  fPanel.HTML.Add('</tr>');
  fPanel.HTML.Add('</thead>');
  fPanel.HTML.Add('<tbody>');
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure THtPanelRenderer.AddRow(const aColumns: array of string);
begin
  var text := '<tr>';

  for var column in aColumns do
    text := text + '<td>' + TXml.EscapeText(column) + '</td>';

  text := text + '</tr>';

  fPanel.HTML.Add(text);
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure THtPanelRenderer.EndTable;
begin
  fPanel.HTML.Add('</tbody>');
  fPanel.HTML.Add('</table>');
end;

{----------------------------------------------------------------------------------------------------------------------}
constructor THtPanelRenderer.Create(const aPanel: THtMarkdownPanel);
begin
  fPanel := aPanel;
end;

{----------------------------------------------------------------------------------------------------------------------}
destructor THtPanelRenderer.Destroy;
begin
  fPanel := nil;

  inherited;
end;

end.
