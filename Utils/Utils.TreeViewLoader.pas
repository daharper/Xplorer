unit Utils.TreeViewLoader;

interface

uses
  System.Generics.Collections,
  Vcl.ComCtrls,
  Aptus.Xml;

type
  /// <summary>
  ///  Loads the TreeView with the XML Objects.
  /// </summary>
  TTreeViewLoader = class
  public
    class procedure Execute(
      const aXml: IBvElement;
      const aTreeView: TTreeView;
      var aMap: TDictionary<TTreeNode, IBvElement>);
  end;

implementation

uses
  System.SysUtils;

{ TTreeViewLoader }

{----------------------------------------------------------------------------------------------------------------------}
class procedure TTreeViewLoader.Execute(
  const aXml: IBvElement;
  const aTreeView: TTreeView;
  var aMap: TDictionary<TTreeNode, IBvElement>);

  procedure AddElement(const aParent: TTreeNode; const aElem: IBvElement);
  begin
    var caption := aElem.Name;

    if (aElem.ElemCount = 0) and (aElem.Value <> '') then
      caption := caption + ': ' + aElem.Value;

    var node := aTreeView.Items.AddChild(aParent, caption);

    aMap.Add(node, aElem);

    for var i := 0 to aElem.AttrCount - 1 do
    begin
      var attr  := aElem.AttrAt(i);
      var child := aTreeView.Items.AddChild(node, Format('@%s = "%s"', [attr.Name, attr.Value]));

      aMap.Add(child, aElem);
    end;

    for var child in aElem.Elems do
      AddElement(node, child);
  end;

begin
  aMap.Clear;

  aTreeView.Items.BeginUpdate;

  try
    aTreeView.Items.Clear;

    if Assigned(aXml) then
    begin
      AddElement(nil, aXml);
      aTreeView.FullExpand;
    end;
  finally
    aTreeView.Items.EndUpdate;
  end;
end;

end.
