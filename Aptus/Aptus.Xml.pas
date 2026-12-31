{-----------------------------------------------------------------------------------------------------------------------
  Project:     Aptus
  Unit:        Aptus.Xml
  Author:      David Harper
  License:     MIT
  History:     2026-12-17 Initial version 0.1
  Purpose:     Text processing and utilities
-----------------------------------------------------------------------------------------------------------------------}

unit Aptus.Xml;

interface

uses
  System.SysUtils,
  System.Generics.Collections,
  System.TypInfo,
  Aptus.Core,
  Aptus.Collections.Core,
  Aptus.Dynamic;

type
  /// <summary>Specifies whether scalar members map to XML attributes or immediate child elements.</summary>
  TXmlSource = (xsAttributes, xsElements, xsAuto);

  /// <summary>Specifies how ambiguous scalar mappings are resolved.</summary>
  TXmlHint = (xhAttribute, xhElement, xhError);

  /// <summary>Represents an XML validation, navigation or mapping error.</summary>
  EBvXmlError = class(Exception);

  IBvElement = interface;

  /// <summary>Specifies the XML name and representation of a mapped member.</summary>
  XmlAttribute = class(TCustomAttribute)
  private
    fName: string;
    fSource: TXmlSource;
  public
    constructor Create(const aName: string); overload;
    constructor Create(const aSource: TXmlSource); overload;
    constructor Create(const aName: string; const aSource: TXmlSource); overload;

    property Name: string read fName;
    property Source: TXmlSource read fSource;
  end;

  /// <summary>Holds the name and text value of an XML attribute.</summary>
  TBvAttribute = record
    Name: string;
    Value: string;
  end;

  /// <summary>Indicates whether a content item is text or a child element.</summary>
  TBvContentKind = (xckText, xckElement);

  /// <summary>Represents one text segment or child element in document order.</summary>
  TBvContent = record
  private
    fKind: TBvContentKind;
    fText: string;
    fElement: IBvElement;

    class function FromElement(const aElement: IBvElement): TBvContent; static;

    class function FromText(const aValue: string): TBvContent; static;
  public
    /// <summary>Returns the child element, or nil for a text item.</summary>
    property Element: IBvElement read fElement;

    /// <summary>Returns the kind of content represented by this item.</summary>
    property Kind: TBvContentKind read fKind;

    /// <summary>Returns the text segment, or an empty string for a child element.</summary>
    property Text: string read fText;
  end;

  /// <summary>Provides access to an XML element, its attributes and its ordered text and child elements.</summary>
  /// <remarks>Names are case-sensitive. Attribute, child and content positions start at zero.</remarks>
  IBvElement = interface(IInterface)
    ['{750DDB22-0ADB-4664-AE45-F1A659774B6D}']

    /// <summary>Adds an attribute and returns the current element for further changes.</summary>
    /// <param name="aName">The case-sensitive attribute name.</param>
    /// <param name="aValue">The unescaped attribute value.</param>
    /// <exception cref="EBvXmlError">The attribute already exists or its name or value is invalid.</exception>
    function A(const aName, aValue: string): IBvElement;

    /// <summary>Appends a detached element as the last child of this element.</summary>
    /// <param name="aElement">A detached TBvElement to attach as a child.</param>
    /// <exception cref="EArgumentNilException">The child is nil.</exception>
    /// <exception cref="EBvXmlError">
    ///   The child is not a TBvElement, already has a parent or would create a cycle.
    /// </exception>
    procedure AddElem(const aElement: IBvElement);

    /// <summary>Adds text after the existing content without replacing text or child elements.</summary>
    /// <param name="aValue">The unescaped text to append. Empty text has no effect.</param>
    /// <exception cref="EBvXmlError">The supplied text contains a character that XML does not allow.</exception>
    procedure AppendText(const aValue: string);

    /// <summary>Returns a dynamic view for accessing child elements and attributes by name.</summary>
    /// <remarks>Accessing a child by name can create it if missing.</remarks>
    function AsDynamic: TDynamic;

    /// <summary>Returns indented XML without adding whitespace to mixed text and child content.</summary>
    function AsPrettyXml: string;

    /// <summary>Returns compact XML for this element and its descendants.</summary>
    function AsXml: string;

    /// <summary>Returns the element's value as a string.</summary>
    function AsStr: TOption<string>; overload;

    /// <summary>Returns the named scalar as a string, or None if absent.</summary>
    function AsStr(const aName: string): TOption<string>; overload;

    /// <summary>Returns the element's value as an integer, or None if conversion fails.</summary>
    function AsInt: TOption<integer>; overload;

    /// <summary>Returns the named scalar as an integer, or None if absent or invalid.</summary>
    function AsInt(const aName: string): TOption<integer>; overload;

    /// <summary>Returns the element's value as a 64-bit integer, or None if conversion fails.</summary>
    function AsInt64: TOption<Int64>; overload;

    /// <summary>Returns the named scalar as a 64-bit integer, or None if absent or invalid.</summary>
    function AsInt64(const aName: string): TOption<Int64>; overload;

    /// <summary>Returns the element's value as a double, or None if conversion fails.</summary>
    function AsDouble: TOption<Double>; overload;

    /// <summary>Returns the named scalar as a double, or None if absent or invalid.</summary>
    function AsDouble(const aName: string): TOption<Double>; overload;

    /// <summary>Returns the element's value as a currency value, or None if conversion fails.</summary>
    function AsMoney: TOption<Currency>; overload;

    /// <summary>Returns the named scalar as a currency value, or None if absent or invalid.</summary>
    function AsMoney(const aName: string): TOption<Currency>; overload;

    /// <summary>Returns the element's value as a boolean, or None if conversion fails.</summary>
    function AsBool: TOption<boolean>; overload;

    /// <summary>Returns the named scalar as a boolean, or None if absent or invalid.</summary>
    function AsBool(const aName: string): TOption<boolean>; overload;

    /// <summary>Returns the element's value as a date, or None if conversion fails.</summary>
    function AsDate: TOption<TDate>; overload;

    /// <summary>Returns the named scalar as a date, or None if absent or invalid.</summary>
    function AsDate(const aName: string): TOption<TDate>; overload;

    /// <summary>Returns the element's value as a date and time, or None if conversion fails.</summary>
    function AsDateTime: TOption<TDateTime>; overload;

    /// <summary>Returns the named scalar as a date and time, or None if absent or invalid.</summary>
    function AsDateTime(const aName: string): TOption<TDateTime>; overload;

    /// <summary>Returns an attribute by its position in attribute order.</summary>
    /// <param name="aIndex">The zero-based position of the attribute.</param>
    /// <exception cref="EArgumentOutOfRangeException">
    ///   The index is negative or greater than or equal to AttrCount.
    /// </exception>
    function AttrAt(const aIndex: integer): TBvAttribute;

    /// <summary>Removes all attributes from the element.</summary>
    procedure ClearAttrs;

    /// <summary>Removes all text content and detaches all child elements.</summary>
    procedure ClearContent;

    /// <summary>Returns the text segment or child element at the requested position in document order.</summary>
    /// <param name="aIndex">The zero-based position of the content item.</param>
    /// <exception cref="EArgumentOutOfRangeException">
    ///   The index is negative or greater than or equal to ContentCount.
    /// </exception>
    function ContentAt(const aIndex: integer): TBvContent;

    /// <summary>Returns a snapshot of all descendants in document order, excluding the current element.</summary>
    function Descendants: TSequence<IBvElement>; overload;

    /// <summary>Returns a snapshot of descendants matching the specified name in document order.</summary>
    /// <param name="aName">The case-sensitive XML element name to match.</param>
    function Descendants(const aName: string): TSequence<IBvElement>; overload;

    /// <summary>Returns a snapshot of descendants satisfying the specified predicate in document order.</summary>
    /// <param name="aPredicate">The predicate used to select matching elements.</param>
    function Descendants(const aPredicate: TConstPredicate<IBvElement>): TSequence<IBvElement>; overload;

    /// <summary>Returns descendants matching the specified name and predicate in document order.</summary>
    /// <param name="aName">The case-sensitive XML element name to match.</param>
    /// <param name="aPredicate">An optional predicate used to further select matching elements.</param>
    function Descendants(const aName: string; const aPredicate: TConstPredicate<IBvElement>): TSequence<IBvElement>; overload;

    /// <summary>Removes and returns a child element, leaving it available to attach elsewhere.</summary>
    /// <param name="aIndex">The zero-based position of the child element.</param>
    /// <exception cref="EArgumentOutOfRangeException">
    ///   The index is negative or greater than or equal to ElemCount.
    /// </exception>
    function DetachElemAt(const aIndex: integer): IBvElement;

    /// <summary>Appends a new child and returns that child so you can add content to it.</summary>
    /// <param name="aName">The case-sensitive child element name.</param>
    /// <param name="aValue">Optional text for the new element.</param>
    /// <exception cref="EBvXmlError">The element name or text is invalid in XML.</exception>
    function E(const aName: string; const aValue: string = ''): IBvElement;

    /// <summary>Returns the first matching child, creating it if no match exists.</summary>
    /// <param name="aName">The case-sensitive child element name.</param>
    /// <exception cref="EBvXmlError">The supplied name is invalid for a new element.</exception>
    function Elem(const aName: string): IBvElement;

    /// <summary>Returns a child by position, counting only elements and skipping text.</summary>
    /// <param name="aIndex">The zero-based position of the child element.</param>
    /// <exception cref="EArgumentOutOfRangeException">
    ///   The index is negative or greater than or equal to ElemCount.
    /// </exception>
    function ElemAt(const aIndex: integer): IBvElement;

    /// <summary>Returns a snapshot of immediate child elements in document order.</summary>
    function Elems: TSequence<IBvElement>;

    /// <summary>Returns the named attribute value, or None if the attribute does not exist.</summary>
    /// <param name="aName">The case-sensitive attribute name.</param>
    function FindAttr(const aName: string): TOption<string>;

    /// <summary>Returns the first matching immediate child, or None if absent, without creating it.</summary>
    /// <param name="aName">The case-sensitive child element name.</param>
    function FindElem(const aName: string): TOption<IBvElement>; overload;

    /// <summary>Returns the first matching immediate child, or None if absent, without creating it.</summary>
    /// <param name="aName">The case-sensitive child element name.</param>
    function FindElem(const aPredicate: TConstPredicate<IBvElement>): TOption<IBvElement>; overload;

    /// <summary>Returns the scalar value of a named attribute or immediate
    /// child element, giving precedence to the attribute if both exist.</summary>
    /// <param name="aName">The case-sensitive name of the value to retrieve.</param>
    /// <returns>The value of the matching attribute or element, or None
    /// if neither exists.</returns>
    function FindScalar(const aName: string): TOption<string>;

    /// <summary>Returns a snapshot of matching immediate children in document order.</summary>
    /// <param name="aName">The case-sensitive child element name.</param>
    function FindElems(const aName: string): TSequence<IBvElement>;

    /// <summary>Finds the first element matching a relative structural path.</summary>
    function FindPath(const aPath: array of string): TOption<IBvElement>;

    /// <summary>Finds all elements matching a relative structural path.</summary>
    function FindPaths(const aPath: array of string): TSequence<IBvElement>;

    /// <summary>Returns the number of attributes.</summary>
    function GetAttrCount: integer;

    /// <summary>Returns the value of the named attribute.</summary>
    /// <param name="aName">The case-sensitive attribute name.</param>
    /// <exception cref="EBvXmlError">The named attribute does not exist.</exception>
    function GetAttribute(const aName: string): string;

    /// <summary>Returns the number of text and child element items in the ordered content.</summary>
    function GetContentCount: integer;

    /// <summary>Returns the number of immediate child elements.</summary>
    function GetElemCount: integer;

    /// <summary>Returns the element name.</summary>
    function GetName: string;

    /// <summary>Returns the parent element, or nil if detached or at the root.</summary>
    function GetParent: IBvElement;

    /// <summary>Returns the concatenated immediate text content, excluding descendants.</summary>
    function GetValue: string;

    /// <summary>Returns True if the named attribute exists.</summary>
    /// <param name="aName">The case-sensitive attribute name.</param>
    function HasAttr(const aName: string): boolean;

    /// <summary>Returns True if a matching immediate child exists, without creating it.</summary>
    /// <param name="aName">The case-sensitive child element name.</param>
    function HasElem(const aName: string): boolean;

    /// <summary>Maps an object graph to the XML element.</summary>
    procedure MapFrom(const aSource: TObject; const aTarget: TXmlSource = xsElements);

    /// <summary>Maps an XML element to an existing object graph.</summary>
    procedure MapTo(const aTarget: TObject; const aSource: TXmlSource = xsAuto; const aHint: TXmlHint = xhError);

    /// <summary>Appends a new child and returns the current element so you can add siblings.</summary>
    /// <param name="aName">The case-sensitive child element name.</param>
    /// <param name="aValue">Optional text for the new element.</param>
    /// <exception cref="EBvXmlError">The element name or text is invalid in XML.</exception>
    function Push(const aName: string; const aValue: string = ''): IBvElement;

    /// <summary>Removes the named attribute, returning True if it existed.</summary>
    /// <param name="aName">The case-sensitive attribute name.</param>
    function RemoveAttr(const aName: string): boolean;

    /// <summary>Adds or updates the named attribute.</summary>
    /// <param name="aName">The case-sensitive attribute name.</param>
    /// <param name="aValue">The unescaped attribute value.</param>
    /// <exception cref="EBvXmlError">The attribute name or value is invalid.</exception>
    procedure SetAttribute(const aName, aValue: string);

    /// <summary>Replaces the direct text of the first matching child or creates the child if missing.</summary>
    /// <param name="aName">The case-sensitive child element name.</param>
    /// <param name="aValue">The replacement text, or an empty string to clear the direct text.</param>
    /// <exception cref="EBvXmlError">The element name or text is invalid in XML.</exception>
    procedure SetElem(const aName: string; const aValue: string = '');

    /// <summary>Replaces all direct text and places the new text before any child elements.</summary>
    /// <param name="aValue">The replacement text, or an empty string to clear the direct text.</param>
    /// <exception cref="EBvXmlError">The supplied text contains a character that XML does not allow.</exception>
    procedure SetValue(const aValue: string);

    /// <summary>Returns the parent element, or nil if there is no parent.</summary>
    function Up: IBvElement;

    /// <summary>Returns the number of attributes.</summary>
    property AttrCount: integer read GetAttrCount;

    /// <summary>Reads, adds or updates an attribute by name.</summary>
    /// <param name="aName">The case-sensitive attribute name.</param>
    /// <exception cref="EBvXmlError">
    ///   A read requests a missing attribute or a write supplies an invalid name or value.
    /// </exception>
    property Attributes[const aName: string]: string read GetAttribute write SetAttribute; default;

    /// <summary>Returns the number of text and child element items in the ordered content.</summary>
    property ContentCount: integer read GetContentCount;

    /// <summary>Returns the number of immediate child elements.</summary>
    property ElemCount: integer read GetElemCount;

    /// <summary>Returns the element name.</summary>
    property Name: string read GetName;

    /// <summary>Returns the parent, or nil for a root or detached element.</summary>
    property Parent: IBvElement read GetParent;

    /// <summary>Reads the combined direct text or replaces it with new text before the child elements.</summary>
    /// <exception cref="EBvXmlError">The supplied text contains a character that XML does not allow.</exception>
    property Value: string read GetValue write SetValue;
  end;

  /// <summary>Builds and edits XML elements with attributes, text and child elements in document order.</summary>
  /// <remarks>
  ///   Use IBvElement to manage the element lifetime. Names are case-sensitive. Attribute, child and content
  ///   positions start at zero.
  /// </remarks>
  TBvElement = class(TExtendedObject, IBvElement)
  private
    fName: string;
    fParent: TBvElement;
    fElemCount: integer;
    fAttributes: TList<TBvAttribute>;
    fContent: TList<TBvContent>;

    function GetName: string; inline;

    function GetAttrCount: integer; inline;

    function GetContentCount: integer; inline;

    function AttrIndexOf(const aName: string): integer;

    function GetParent: IBvElement; inline;

    function GetElemCount: integer; inline;

    function ElemContentIndex(const aIndex: integer): integer;

    function GetAttribute(const aName: string): string;

    function GetValue: string;

    procedure SetValue(const aValue: string);

    procedure SetAttribute(const aName, aValue: string);
  public
    /// <summary>Adds an attribute and returns the current element for further changes.</summary>
    /// <param name="aName">The case-sensitive attribute name.</param>
    /// <param name="aValue">The unescaped attribute value.</param>
    /// <exception cref="EBvXmlError">The attribute already exists or its name or value is invalid.</exception>
    function A(const aName, aValue: string): IBvElement;

    /// <summary>Appends a detached element as the last child of this element.</summary>
    /// <param name="aElement">A detached TBvElement to attach as a child.</param>
    /// <exception cref="EArgumentNilException">The child is nil.</exception>
    /// <exception cref="EBvXmlError">
    ///   The child is not a TBvElement, already has a parent or would create a cycle.
    /// </exception>
    procedure AddElem(const aElement: IBvElement);

    /// <summary>Adds text after the existing content without replacing text or child elements.</summary>
    /// <param name="aValue">The unescaped text to append. Empty text has no effect.</param>
    /// <exception cref="EBvXmlError">The supplied text contains a character that XML does not allow.</exception>
    procedure AppendText(const aValue: string);

    /// <summary>Returns indented XML without adding whitespace to mixed text and child content.</summary>
    function AsPrettyXml: string;

    /// <summary>Returns compact XML for this element and its descendants.</summary>
    function AsXml: string;

    /// <summary>Returns the element's value as a string.</summary>
    function AsStr: TOption<string>; overload;

    /// <summary>Returns the named scalar as a string, or None if absent.</summary>
    function AsStr(const aName: string): TOption<string>; overload;

    /// <summary>Returns the element's value as an integer, or None if conversion fails.</summary>
    function AsInt: TOption<integer>; overload;

    /// <summary>Returns the named scalar as an integer, or None if absent or invalid.</summary>
    function AsInt(const aName: string): TOption<integer>; overload;

    /// <summary>Returns the element's value as a 64-bit integer, or None if conversion fails.</summary>
    function AsInt64: TOption<Int64>; overload;

    /// <summary>Returns the named scalar as a 64-bit integer, or None if absent or invalid.</summary>
    function AsInt64(const aName: string): TOption<Int64>; overload;

    /// <summary>Returns the element's value as a double, or None if conversion fails.</summary>
    function AsDouble: TOption<Double>; overload;

    /// <summary>Returns the named scalar as a double, or None if absent or invalid.</summary>
    function AsDouble(const aName: string): TOption<Double>; overload;

    /// <summary>Returns the element's value as a currency value, or None if conversion fails.</summary>
    function AsMoney: TOption<Currency>; overload;

    /// <summary>Returns the named scalar as a currency value, or None if absent or invalid.</summary>
    function AsMoney(const aName: string): TOption<Currency>; overload;

    /// <summary>Returns the element's value as a boolean, or None if conversion fails.</summary>
    function AsBool: TOption<boolean>; overload;

    /// <summary>Returns the named scalar as a boolean, or None if absent or invalid.</summary>
    function AsBool(const aName: string): TOption<boolean>; overload;

    /// <summary>Returns the element's value as a date, or None if conversion fails.</summary>
    function AsDate: TOption<TDate>; overload;

    /// <summary>Returns the named scalar as a date, or None if absent or invalid.</summary>
    function AsDate(const aName: string): TOption<TDate>; overload;

    /// <summary>Returns the element's value as a date and time, or None if conversion fails.</summary>
    function AsDateTime: TOption<TDateTime>; overload;

    /// <summary>Returns the named scalar as a date and time, or None if absent or invalid.</summary>
    function AsDateTime(const aName: string): TOption<TDateTime>; overload;

    /// <summary>Returns an attribute by its position in attribute order.</summary>
    /// <param name="aIndex">The zero-based position of the attribute.</param>
    /// <exception cref="EArgumentOutOfRangeException">
    ///   The index is negative or greater than or equal to AttrCount.
    /// </exception>
    function AttrAt(const aIndex: integer): TBvAttribute;

    /// <summary>Removes all attributes from the element.</summary>
    procedure ClearAttrs;

    /// <summary>Removes all text content and detaches all child elements.</summary>
    procedure ClearContent;

    /// <summary>Returns the text segment or child element at the requested position in document order.</summary>
    /// <param name="aIndex">The zero-based position of the content item.</param>
    /// <exception cref="EArgumentOutOfRangeException">
    ///   The index is negative or greater than or equal to ContentCount.
    /// </exception>
    function ContentAt(const aIndex: integer): TBvContent;

    /// <summary>Creates a detached element with the specified name and optional text value.</summary>
    /// <param name="aName">The XML name of the new element.</param>
    /// <param name="aValue">Optional text for the new element.</param>
    /// <exception cref="EBvXmlError">The element name or text is invalid in XML.</exception>
    constructor Create(const aName: string; const aValue: string = '');

    /// <summary>Returns a snapshot of all descendants in document order, excluding the current element.</summary>
    function Descendants: TSequence<IBvElement>; overload;

    /// <summary>Returns a snapshot of descendants matching the specified name in document order.</summary>
    /// <param name="aName">The case-sensitive XML element name to match.</param>
    function Descendants(const aName: string): TSequence<IBvElement>; overload;

    /// <summary>Returns a snapshot of descendants satisfying the specified predicate in document order.</summary>
    /// <param name="aPredicate">The predicate used to select matching elements.</param>
    function Descendants(const aPredicate: TConstPredicate<IBvElement>): TSequence<IBvElement>; overload;

    /// <summary>Returns descendants matching the specified name and predicate in document order.</summary>
    /// <param name="aName">The case-sensitive XML element name to match.</param>
    /// <param name="aPredicate">An optional predicate used to further select matching elements.</param>
    function Descendants(const aName: string; const aPredicate: TConstPredicate<IBvElement>): TSequence<IBvElement>; overload;

    /// <summary>Releases the element's resources and detaches its children.</summary>
    destructor Destroy; override;

    /// <summary>Removes and returns a child element, leaving it available to attach elsewhere.</summary>
    /// <param name="aIndex">The zero-based position of the child element.</param>
    /// <exception cref="EArgumentOutOfRangeException">
    ///   The index is negative or greater than or equal to ElemCount.
    /// </exception>
    function DetachElemAt(const aIndex: integer): IBvElement;

    /// <summary>Appends a new child and returns that child so you can add content to it.</summary>
    /// <param name="aName">The case-sensitive child element name.</param>
    /// <param name="aValue">Optional text for the new element.</param>
    /// <exception cref="EBvXmlError">The element name or text is invalid in XML.</exception>
    function E(const aName: string; const aValue: string = ''): IBvElement;

    /// <summary>Returns the first matching child, creating it if no match exists.</summary>
    /// <param name="aName">The case-sensitive child element name.</param>
    /// <exception cref="EBvXmlError">The supplied name is invalid for a new element.</exception>
    function Elem(const aName: string): IBvElement;

    /// <summary>Returns a child by position, counting only elements and skipping text.</summary>
    /// <param name="aIndex">The zero-based position of the child element.</param>
    /// <exception cref="EArgumentOutOfRangeException">
    ///   The index is negative or greater than or equal to ElemCount.
    /// </exception>
    function ElemAt(const aIndex: integer): IBvElement;

    /// <summary>Returns a snapshot of immediate child elements in document order.</summary>
    function Elems: TSequence<IBvElement>;

    /// <summary>Returns the named attribute value, or None if the attribute does not exist.</summary>
    /// <param name="aName">The case-sensitive attribute name.</param>
    function FindAttr(const aName: string): TOption<string>;

    /// <summary>Returns the first matching immediate child, or None if absent, without creating it.</summary>
    /// <param name="aName">The case-sensitive child element name.</param>
    function FindElem(const aName: string): TOption<IBvElement>; overload;

    /// <summary>Returns the first matching immediate child, or None if absent, without creating it.</summary>
    /// <param name="aName">The case-sensitive child element name.</param>
    function FindElem(const aPredicate: TConstPredicate<IBvElement>): TOption<IBvElement>; overload;

    /// <summary>Returns the scalar value of a named attribute or immediate
    /// child element, giving precedence to the attribute if both exist.</summary>
    /// <param name="aName">The case-sensitive name of the value to retrieve.</param>
    /// <returns>The value of the matching attribute or element, or None
    /// if neither exists.</returns>
    function FindScalar(const aName: string): TOption<string>;

    /// <summary>Returns a snapshot of matching immediate children in document order.</summary>
    /// <param name="aName">The case-sensitive child element name.</param>
    function FindElems(const aName: string): TSequence<IBvElement>;

    /// <summary>Finds the first element matching a relative structural path.</summary>
    function FindPath(const aPath: array of string): TOption<IBvElement>;

    /// <summary>Finds all elements matching a relative structural path.</summary>
    function FindPaths(const aPath: array of string): TSequence<IBvElement>;

    /// <summary>Returns True if the named attribute exists.</summary>
    /// <param name="aName">The case-sensitive attribute name.</param>
    function HasAttr(const aName: string): boolean;

    /// <summary>Returns True if a matching immediate child exists, without creating it.</summary>
    /// <param name="aName">The case-sensitive child element name.</param>
    function HasElem(const aName: string): boolean;

    /// <summary>Maps an object graph to the XML element.</summary>
    procedure MapFrom(const aSource: TObject; const aTarget: TXmlSource = xsElements);

    /// <summary>Maps an XML element to an existing object graph.</summary>
    procedure MapTo(const aTarget: TObject; const aSource: TXmlSource = xsAuto; const aHint: TXmlHint = xhError);

    /// <summary>Handles dynamic requests to read or change XML content and produce XML text.</summary>
    /// <param name="aInvocation">The requested member, operation and arguments.</param>
    /// <exception cref="EBvXmlError">
    ///   The requested XML value is missing or the supplied name or text is invalid.
    /// </exception>
    /// <exception cref="EDynamicMemberNotFound">The operation or argument count is unsupported.</exception>
    function MethodMissing(const aInvocation: TDynamicInvocation): Variant; override;

    /// <summary>Appends a new child and returns the current element so you can add siblings.</summary>
    /// <param name="aName">The case-sensitive child element name.</param>
    /// <param name="aValue">Optional text for the new element.</param>
    /// <exception cref="EBvXmlError">The element name or text is invalid in XML.</exception>
    function Push(const aName: string; const aValue: string = ''): IBvElement;

    /// <summary>Removes the named attribute, returning True if it existed.</summary>
    /// <param name="aName">The case-sensitive attribute name.</param>
    function RemoveAttr(const aName: string): boolean;

    /// <summary>Replaces the direct text of the first matching child or creates the child if missing.</summary>
    /// <param name="aName">The case-sensitive child element name.</param>
    /// <param name="aValue">The replacement text, or an empty string to clear the direct text.</param>
    /// <exception cref="EBvXmlError">The element name or text is invalid in XML.</exception>
    procedure SetElem(const aName: string; const aValue: string = '');

    /// <summary>Returns the parent element, or nil if there is no parent.</summary>
    function Up: IBvElement;

    /// <summary>Returns the number of attributes.</summary>
    property AttrCount: integer read GetAttrCount;

    /// <summary>Reads, adds or updates an attribute by name.</summary>
    /// <param name="aName">The case-sensitive attribute name.</param>
    /// <exception cref="EBvXmlError">
    ///   A read requests a missing attribute or a write supplies an invalid name or value.
    /// </exception>
    property Attributes[const aName: string]: string read GetAttribute write SetAttribute; default;

    /// <summary>Returns the number of text and child element items in the ordered content.</summary>
    property ContentCount: integer read GetContentCount;

    /// <summary>Returns the number of immediate child elements.</summary>
    property ElemCount: integer read GetElemCount;

    /// <summary>Returns the element name.</summary>
    property Name: string read GetName;

    /// <summary>Returns the parent, or nil for a root or detached element.</summary>
    property Parent: IBvElement read GetParent;

    /// <summary>Reads the combined direct text or replaces it with new text before the child elements.</summary>
    /// <exception cref="EBvXmlError">The supplied text contains a character that XML does not allow.</exception>
    property Value: string read GetValue write SetValue;
  end;

  /// <summary>Creates, parses and validates XML and maps values between XML, records and objects.</summary>
  /// <remarks>Use MapFrom and MapTo for records and ToXml and ToObject for object hierarchies.</remarks>
  TXml = class
  private
    class procedure MapToInstance(
      const aElement: IBvElement;
      const aInstance: Pointer;
      const aType: PTypeInfo;
      const aSource: TXmlSource;
      const aIgnoreClassProperties: boolean = false;
      const aHint: TXmlHint = xhError); static;

    class procedure MapFromInstance(
      const aInstance: Pointer;
      const aType: PTypeInfo;
      const aElement: IBvElement;
      const aTarget: TXmlSource;
      const aIgnoreClassProperties: boolean = false); static;
  public
    /// <summary>Decodes predefined XML entities and numeric character references.</summary>
    /// <param name="aValue">Text containing XML entity or character references.</param>
    /// <exception cref="EBvXmlError">
    ///   The text contains an invalid character or an unknown, incomplete or invalid reference.
    /// </exception>
    class function DecodeEntities(const aValue: string): string; static;

    /// <summary>Escapes text for use in a double-quoted XML attribute.</summary>
    /// <param name="aValue">The unescaped text to encode.</param>
    /// <exception cref="EBvXmlError">The text contains a character that XML does not allow.</exception>
    class function EscapeAttr(const aValue: string): string; static;

    /// <summary>Escapes text for use as XML element character data.</summary>
    /// <param name="aValue">The unescaped text to encode.</param>
    /// <exception cref="EBvXmlError">The text contains a character that XML does not allow.</exception>
    class function EscapeText(const aValue: string): string; static;

    /// <summary>Returns True if the supplied text is a valid XML 1.0 name.</summary>
    /// <param name="aName">The candidate element or attribute name.</param>
    class function IsValidName(const aName: string): boolean; static;

    /// <summary>Returns True if the supplied text contains only valid XML 1.0 characters.</summary>
    /// <param name="aValue">The text to check.</param>
    class function IsValidText(const aValue: string): boolean; static;

    /// <summary>Writes public scalar fields of a record to attributes or immediate child elements.</summary>
    /// <param name="aSource">The record whose fields to read.</param>
    /// <param name="aElement">The element to update.</param>
    /// <param name="aTarget">Where to write scalar values. Defaults to child elements.</param>
    /// <exception cref="EArgumentNilException">The element is nil.</exception>
    /// <exception cref="EArgumentOutOfRangeException">The mapping mode is invalid.</exception>
    /// <exception cref="EBvXmlError">A member cannot be mapped to a valid XML name and value.</exception>
    class procedure MapFrom<T: record>(
      const aSource: T;
      const aElement: IBvElement;
      const aTarget: TXmlSource = xsElements); static;

    /// <summary>Updates a record from the scalar values of an XML element.</summary>
    /// <remarks>Missing members retain their existing values.</remarks>
    class procedure MapTo<T: record>(
      const aElement: IBvElement;
      var aTarget: T;
      const aSource: TXmlSource = xsAuto;
      const aHint: TXmlHint = xhError); static;

    /// <summary>Creates a dynamic XML builder whose first element becomes the document root.</summary>
    class function New: TDynamic; overload; static;

    /// <summary>Creates a dynamic root element with the supplied XML name.</summary>
    /// <param name="aName">The name of the root element.</param>
    /// <exception cref="EBvXmlError">The name is not a valid XML name.</exception>
    class function New(const aName: string): TDynamic; overload; static;

    /// <summary>Returns the parsed root element on success or a description of the XML error on failure.</summary>
    /// <param name="aXml">The XML document to parse.</param>
    /// <param name="aMaxDepth">The maximum nesting depth, counting the root as level one. Defaults to 256.</param>
    /// <exception cref="EArgumentOutOfRangeException">The maximum depth is less than one.</exception>
    /// <remarks>Excessive nesting, DTDs and external entities produce a failed result.</remarks>
    class function Parse(const aXml: string; const aMaxDepth: integer = 256): TResult<IBvElement>; static;

    /// <summary>Returns the parsed root element on success or a description of the XML error on failure.</summary>
    /// <param name="aPath">The path to the XML file to parse.</param>
    /// <param name="aMaxDepth">The maximum nesting depth, counting the root as level one. Defaults to 256.</param>
    /// <exception cref="EArgumentOutOfRangeException">The maximum depth is less than one.</exception>
    /// <remarks>Excessive nesting, DTDs and external entities produce a failed result.</remarks>
    class function ParseFile(const aPath: string; const aMaxDepth: integer = 256): TResult<IBvElement>; static;

    /// <summary>Updates an existing object and its nested objects and lists from an XML element.</summary>
    /// <param name="aElement">The element to read.</param>
    /// <param name="aTarget">The object to update. Missing members keep their values.</param>
    /// <param name="aSource">Where to read scalar values. Defaults to automatic resolution.</param>
    /// <param name="aHint">How to resolve ambiguous scalar representations. Defaults to an error.</param>
    /// <exception cref="EArgumentNilException">The element or object is nil.</exception>
    /// <exception cref="EArgumentOutOfRangeException">The mapping mode is invalid.</exception>
    /// <exception cref="EBvXmlError">
    ///   A value cannot be converted or the object hierarchy cannot accept the XML data.
    /// </exception>
    /// <remarks>
    ///   Nested objects and owning lists present in the XML must already be initialised. Mapped lists have
    ///   their contents replaced.
    /// </remarks>
    class procedure ToObject(
      const aElement: IBvElement;
      const aTarget: TObject;
      const aSource: TXmlSource = xsAuto;
      const aHint: TXmlHint = xhError); overload; static;

    /// <summary>Creates an object of type T and populates its properties and nested objects from XML.</summary>
    /// <param name="aElement">The element to read.</param>
    /// <param name="aSource">Where to read scalar values. Defaults to automatic resolution.</param>
    /// <param name="aHint">How to resolve ambiguous scalar representations. Defaults to an error.</param>
    /// <exception cref="EArgumentNilException">The element is nil.</exception>
    /// <exception cref="EArgumentOutOfRangeException">The mapping mode is invalid.</exception>
    /// <exception cref="EBvXmlError">
    ///   A value cannot be converted or the object hierarchy cannot accept the XML data.
    /// </exception>
    /// <remarks>
    ///   The caller owns the returned object. Nested objects and owning lists present in the XML must already
    ///   be initialised. Mapped lists have their contents replaced.
    /// </remarks>
    class function ToObject<T: class, constructor>(
      const aElement: IBvElement;
      const aSource: TXmlSource = xsAuto;
      const aHint: TXmlHint = xhError): T; overload; static;

    /// <summary>Writes an object and its nested objects and lists into an existing XML element.</summary>
    /// <param name="aSource">The object whose properties to read.</param>
    /// <param name="aElement">The element to update.</param>
    /// <param name="aTarget">Where to write scalar values. Defaults to child elements.</param>
    /// <exception cref="EArgumentNilException">The element or object is nil.</exception>
    /// <exception cref="EArgumentOutOfRangeException">The mapping mode is invalid.</exception>
    /// <exception cref="EBvXmlError">
    ///   The object graph contains a cycle, an unsupported member or invalid XML data.
    /// </exception>
    class procedure ToXml(
      const aSource: TObject;
      const aElement: IBvElement;
      const aTarget: TXmlSource = xsElements); overload; static;

    /// <summary>Creates a named root element and fills it from an object and its nested objects and lists.</summary>
    /// <param name="aSource">The object whose properties to read.</param>
    /// <param name="aName">The XML name of the new root element.</param>
    /// <param name="aTarget">Where to write scalar values. Defaults to child elements.</param>
    /// <exception cref="EArgumentNilException">The source object is nil.</exception>
    /// <exception cref="EArgumentOutOfRangeException">The mapping mode is invalid.</exception>
    /// <exception cref="EBvXmlError">
    ///   The root name is invalid or the object graph cannot be represented as XML.
    /// </exception>
    class function ToXml(
      const aSource: TObject;
      const aName: string;
      const aTarget: TXmlSource = xsElements): IBvElement; overload; static;

    /// <summary>
    /// Serializes an object graph to an XML element, inferring the root
    /// element name from the object's class name.
    /// </summary>
    /// <remarks>
    /// A conventional Delphi 'T' class prefix is removed.
    /// A class-level Xml attribute may override the inferred root name.
    /// Scalar members are serialized as elements by default, unless
    /// overridden by member-level Xml attributes.
    /// </remarks>
    /// <exception cref="EBvXmlError">
    /// Raised if the source object is nil or XML serialization fails.
    /// </exception>
    class function ToXml(const aSource: TObject): IBvElement; overload; static;

  end;

implementation

uses
  System.IOUtils,
  System.Variants,
  System.Rtti,
  Aptus.Reflection,
  Aptus.Conversions,
  Aptus.Text;

type
  TBvMappedMember = record
    Name: string;
    Source: TXmlSource;
    ValueType: TRttiType;
    PropertyInfo: TRttiProperty;
    FieldInfo: TRttiField;

    function GetValue(const aInstance: Pointer): TValue;
    procedure SetValue(const aInstance: Pointer; const aValue: TValue);
  end;

  TBvMappedAssignment = record
    Member: TBvMappedMember;
    Value: TValue;
  end;

  TBvMappedText = record
    Name: string;
    Text: string;
    Source: TXmlSource;
  end;

  TBvEntry = class(TExtendedObject)
  private
    fRoot: IBvElement;

    function ResolveRoot(const aName: string; const aCreate: boolean): IBvElement;
  protected
    function MethodMissing(const aInvocation: TDynamicInvocation): Variant; override;
  end;

  TBvParser = class
  private
    fCursor: TTextCursor;
    fRoot: IBvElement;
    fCurrent: IBvElement;
    fDepth: integer;
    fMaxDepth: integer;

    procedure Fail(const aMessage: string);
    procedure Expect(const aValue: string);
    procedure SkipWhitespace;

    function ReadAttrValue: string;
    procedure ReadAttribute(const aElement: IBvElement);
    procedure ReadComment;
    procedure ReadCData;
    function ReadDeclarationValue: string;
    procedure ReadDeclaration;
    procedure ReadProcessingInstruction(const aAllowDeclaration: boolean);
    function ReadName: string;
    procedure ReadStartElement;
    procedure ReadEndElement;
    procedure ReadText;
  public
    constructor Create(const aXml: string; const aMaxDepth: integer);

    function Parse: IBvElement;
  end;

  TXmlMapper = class
  public
    /// <summary>Maps an XML tree to an existing object graph.</summary>
    /// <remarks>Ambiguous scalar representations are resolved using aHint.</remarks>
    class procedure MapTo(
      const aElement: IBvElement;
      const aTarget: TObject;
      const aSource: TXmlSource = xsAuto;
      const aHint: TXmlHint = xhError); static;

    /// <summary>Maps an object graph to an XML tree.</summary>
    class procedure MapFrom(
      const aSource: TObject;
      const aElement: IBvElement;
      const aTarget: TXmlSource = xsElements); static;
  end;

{$region 'functions'}

procedure MapXmlObject(
  const aElement: IBvElement;
  const aObject: TObject;
  var aContext: TRttiContext;
  const aPath: TList<TObject>;
  const aMode: TXmlSource;
  const aReadFromXml: boolean;
  const aHint: TXmlHint = xhError); forward;

{----------------------------------------------------------------------------------------------------------------------}
function IsXmlMappedProperty(const aProperty: TRttiProperty): boolean;
begin
  Result := (aProperty.Visibility in [mvPublic, mvPublished]) and
            aProperty.IsReadable and
            aProperty.IsWritable and
            Assigned(aProperty.PropertyType);
end;

{----------------------------------------------------------------------------------------------------------------------}
function IsXmlWhitespace(const aValue: string): boolean;
begin
  for var ch in aValue do
    if not CharInSet(ch, [' ', #9, #10, #13]) then
      exit(false);

  Result := true;
end;

{----------------------------------------------------------------------------------------------------------------------}
function CanFormatXmlChildren(const aElement: IBvElement): boolean;
begin
  if aElement.ElemCount = 0 then exit(false);

  if aElement.FindAttr('xml:space').OrElse('') = 'preserve' then exit(false);

  for var i := 0 to Pred(aElement.ContentCount) do
  begin
    var content := aElement.ContentAt(i);

    if content.Kind = xckText then
      if not IsXmlWhitespace(content.Text) then exit(false);
  end;

  Result := true;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure ResolveXmlMetadata(const aObject: TRttiObject; var aName: string; var aSource: TXmlSource);
begin
  for var attr in aObject.GetAttributes do
    if attr is XmlAttribute then
    begin
      var metadata := XmlAttribute(attr);

      if metadata.Name <> '' then
        aName := metadata.Name;

      if not (metadata.Source in [xsAttributes, xsElements]) then
        raise EBvXmlError.CreateFmt(
          'Invalid XML representation for "%s"', [aName]);

      aSource := metadata.Source;

      exit;
    end;
end;

{----------------------------------------------------------------------------------------------------------------------}
function GetXmlMappedMembers(
  const aType: TRttiType;
  const aIgnoreClassProperties: boolean = false;
  const aSource: TXmlSource = xsElements): TArray<TBvMappedMember>;
begin
  Result := nil;

  var count := 0;

  case aType.TypeKind of
    tkClass:
    begin
      var properties := aType.GetProperties;

      SetLength(Result, Length(properties));

      for var prop in properties do
      begin
        if not IsXmlMappedProperty(prop) then continue;

        if aIgnoreClassProperties then
          if prop.PropertyType.TypeKind = tkClass then continue;

        Result[count].Name := prop.Name;
        Result[count].Source := aSource;
        Result[count].ValueType := prop.PropertyType;
        Result[count].PropertyInfo := prop;

        ResolveXmlMetadata(prop, Result[count].Name, Result[count].Source);

        Inc(count);
      end;
    end;

    tkRecord, tkMRecord:
    begin
      var fields := aType.GetDeclaredFields;

      SetLength(Result, Length(fields));

      for var field in fields do
      begin
        if field.Visibility <> mvPublic then continue;
        if not Assigned(field.FieldType) then continue;

        Result[count].Name := field.Name;
        Result[count].Source := aSource;
        Result[count].ValueType := field.FieldType;
        Result[count].FieldInfo := field;

        ResolveXmlMetadata(field,
          Result[count].Name,
          Result[count].Source);

        Inc(count);
      end;

      if count = 0 then
        raise EBvXmlError.Create('Record has no mappable public fields');
    end;
  else
    raise EBvXmlError.Create('Expected a class or record type');
  end;

  SetLength(Result, count);
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure CheckXmlMappedType(const aMember: TBvMappedMember);
const
  MAP_ERR = 'Unsupported mapping type "%s" for property "%s"';
begin
  var info := aMember.ValueType.Handle;

  case info^.Kind of
    tkString, tkLString, tkWString, tkUString,
    tkChar, tkWChar,
    tkInteger, tkInt64,
    tkEnumeration:
      exit;

    tkFloat:
      if GetTypeData(info)^.FloatType in
        [ftSingle, ftDouble, ftExtended, ftCurr] then
        exit;

    tkRecord:
      if info = TypeInfo(TGUID) then
        exit;
  end;

  raise EBvXmlError.CreateFmt(MAP_ERR, [aMember.ValueType.Name, aMember.Name]);
end;

{----------------------------------------------------------------------------------------------------------------------}
function IsXmlNameStart(const aValue: integer): boolean;
begin
  Result :=
    (aValue = Ord(':')) or
    (aValue = Ord('_')) or
    ((aValue >= $41) and (aValue <= $5A)) or
    ((aValue >= $61) and (aValue <= $7A)) or
    ((aValue >= $C0) and (aValue <= $D6)) or
    ((aValue >= $D8) and (aValue <= $F6)) or
    ((aValue >= $F8) and (aValue <= $2FF)) or
    ((aValue >= $370) and (aValue <= $37D)) or
    ((aValue >= $37F) and (aValue <= $1FFF)) or
    ((aValue >= $200C) and (aValue <= $200D)) or
    ((aValue >= $2070) and (aValue <= $218F)) or
    ((aValue >= $2C00) and (aValue <= $2FEF)) or
    ((aValue >= $3001) and (aValue <= $D7FF)) or
    ((aValue >= $F900) and (aValue <= $FDCF)) or
    ((aValue >= $FDF0) and (aValue <= $FFFD)) or
    ((aValue >= $10000) and (aValue <= $EFFFF));
end;

{----------------------------------------------------------------------------------------------------------------------}
function IsXmlNameChar(const aValue: integer): boolean;
begin
  Result :=
    IsXmlNameStart(aValue) or
    (aValue = Ord('-')) or
    (aValue = Ord('.')) or
    (aValue = $B7) or
    ((aValue >= $30) and (aValue <= $39)) or
    ((aValue >= $300) and (aValue <= $36F)) or
    ((aValue >= $203F) and (aValue <= $2040));
end;

{----------------------------------------------------------------------------------------------------------------------}
function IsXmlChar(const aValue: integer): boolean;
begin
  Result :=
    (aValue = $9) or
    (aValue = $A) or
    (aValue = $D) or
    ((aValue >= $20) and (aValue <= $D7FF)) or
    ((aValue >= $E000) and (aValue <= $FFFD)) or
    ((aValue >= $10000) and (aValue <= $10FFFF));
end;

{----------------------------------------------------------------------------------------------------------------------}
function IsXmlEncodingName(const aValue: string): boolean;
begin
  if aValue = '' then exit(false);

  case aValue[1] of
    'A'..'Z', 'a'..'z': ;
  else
    exit(false);
  end;

  for var i := 2 to Length(aValue) do
    case aValue[i] of
      'A'..'Z', 'a'..'z', '0'..'9', '.', '_', '-': ;
    else
      exit(false);
    end;

  Result := true;
end;

{----------------------------------------------------------------------------------------------------------------------}
function DecodeXmlEntity(const aEntity: string): string;
begin
  if aEntity = 'amp'  then exit('&');
  if aEntity = 'lt'   then exit('<');
  if aEntity = 'gt'   then exit('>');
  if aEntity = 'quot' then exit('"');
  if aEntity = 'apos' then exit('''');

  if aEntity = '' then
    raise EBvXmlError.Create('Empty XML entity');

  if aEntity[1] <> '#' then
    raise EBvXmlError.Create('Unknown XML entity');

  var radix := 10;
  var start := 2;

  if Length(aEntity) >= 2 then
    if aEntity[2] = 'x' then
    begin
      radix := 16;
      start := 3;
    end;

  if start > Length(aEntity) then
    raise EBvXmlError.Create('Empty XML character reference');

  var codePoint := 0;

  for var i := start to Length(aEntity) do
  begin
    var digit: integer;

    case aEntity[i] of
      '0'..'9': digit := Ord(aEntity[i]) - Ord('0');
      'a'..'f': digit := Ord(aEntity[i]) - Ord('a') + 10;
      'A'..'F': digit := Ord(aEntity[i]) - Ord('A') + 10;
    else
      raise EBvXmlError.Create('Invalid XML character reference');
    end;

    if digit >= radix then
      raise EBvXmlError.Create('Invalid XML character reference');

    if codePoint > ($10FFFF - digit) div radix then
      raise EBvXmlError.Create('XML character reference out of range');

    codePoint := codePoint * radix + digit;
  end;

  if not IsXmlChar(codePoint) then
    raise EBvXmlError.Create('Invalid XML character reference');

  var decoded := TConvert.CodePointToStr(codePoint);

  Result := decoded.Value;
end;

{----------------------------------------------------------------------------------------------------------------------}
function EscapeXml(const aValue: string; const aAttribute: boolean): string;
begin
  if not TXml.IsValidText(aValue) then
    raise EBvXmlError.Create('Invalid XML character');

  var builder: TStringBuilder := nil;
  var start := 1;

  try
    for var i := 1 to Length(aValue) do
    begin
      var replacement := '';

      case aValue[i] of
        '&': replacement := '&amp;';
        '<': replacement := '&lt;';
        '>': replacement := '&gt;';

        '"':
          if aAttribute then
            replacement := '&quot;';

        #9:
          if aAttribute then
            replacement := '&#9;';

        #10:
          if aAttribute then
            replacement := '&#10;';

        #13:
          replacement := '&#13;';
      end;

      if replacement = '' then continue;

      if not Assigned(builder) then
        builder := TStringBuilder.Create(Length(aValue));

      if i > start then
        builder.Append(Copy(aValue, start, i - start));

      builder.Append(replacement);

      start := Succ(i);
    end;

    if not Assigned(builder) then
      exit(aValue);

    if start <= Length(aValue) then
      builder.Append(Copy(aValue, start, MaxInt));

    Result := builder.ToString;
  finally
    builder.Free;
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
function ReadXmlElementText(const aElement: IBvElement; const aName: string): TOption<string>;
begin
  var matches := aElement.FindElems(aName);

  if matches.Count = 0 then
    exit(TOption<string>.None);

  if matches.Count > 1 then
    raise EBvXmlError.CreateFmt('Multiple elements found for property "%s"', [aName]);

  var child := matches[0];

  if child.ElemCount > 0 then
    raise EBvXmlError.CreateFmt('Expected a scalar value for property "%s"', [aName]);

  Result := TOption<string>.Some(child.Value);
end;

{----------------------------------------------------------------------------------------------------------------------}
function ReadXmlMappingText(const aElement: IBvElement;
  const aName: string; const aSource: TXmlSource;
  const aHint: TXmlHint = xhError): TOption<string>;
begin
  case aSource of
    xsAttributes:
      Result := aElement.FindAttr(aName);

    xsElements:
      Result := ReadXmlElementText(aElement, aName);

    xsAuto:
    begin
      var attr := aElement.FindAttr(aName);
      var elem := ReadXmlElementText(aElement, aName);

      if attr.IsNone then exit(elem);
      if elem.IsNone then exit(attr);

      case aHint of
        xhAttribute:
          Result := attr;

        xhElement:
          Result := elem;

        xhError:
          raise EBvXmlError.CreateFmt('Ambiguous scalar mapping for property "%s"', [aName]);
      else
        raise EArgumentOutOfRangeException.Create('Invalid XML mapping hint');
      end;
    end;
  else
    raise EArgumentOutOfRangeException.Create('Invalid XML mapping source');
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure WriteXmlElement(
  const aElement: IBvElement;
  const aBuilder: TStringBuilder;
  const aPretty: boolean;
  const aDepth: integer = 0);
begin
  aBuilder.Append('<');
  aBuilder.Append(aElement.Name);

  for var i := 0 to Pred(aElement.AttrCount) do
  begin
    var attr := aElement.AttrAt(i);

    aBuilder.Append(' ');
    aBuilder.Append(attr.Name);
    aBuilder.Append('="');
    aBuilder.Append(TXml.EscapeAttr(attr.Value));
    aBuilder.Append('"');
  end;

  if aElement.ContentCount = 0 then
  begin
    aBuilder.Append('/>');
    exit;
  end;

  aBuilder.Append('>');

  var formatChildren := aPretty and CanFormatXmlChildren(aElement);

  for var i := 0 to Pred(aElement.ContentCount) do
  begin
    var content := aElement.ContentAt(i);

    case content.Kind of
      xckText:
        if not formatChildren then
          aBuilder.Append(TXml.EscapeText(content.Text));

      xckElement:
      begin
        if formatChildren then
        begin
          aBuilder.Append(sLineBreak);
          aBuilder.Append(StringOfChar(' ', Succ(aDepth) * 2));
        end;

        WriteXmlElement(content.Element, aBuilder, formatChildren, Succ(aDepth));
      end;
    end;
  end;

  if formatChildren then
  begin
    aBuilder.Append(sLineBreak);
    aBuilder.Append(StringOfChar(' ', aDepth * 2));
  end;

  aBuilder.Append('</');
  aBuilder.Append(aElement.Name);
  aBuilder.Append('>');
end;

{----------------------------------------------------------------------------------------------------------------------}
function SerializeXmlElement(const aElement: IBvElement; const aPretty: boolean): string;
begin
  var builder := TStringBuilder.Create;

  try
    WriteXmlElement(aElement, builder, aPretty);

    Result := builder.ToString;
  finally
    builder.Free;
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
function XmlDynamicValue(const aValue: Variant): string;
begin
  Result := VarToStr(aValue);

  if not TXml.IsValidText(Result) then
    raise EBvXmlError.Create('Invalid XML value');
end;

{----------------------------------------------------------------------------------------------------------------------}
function XmlDynamicAttrName(const aValue: Variant): string;
begin
  Result := VarToStr(aValue);

  if not TXml.IsValidName(Result) then
    raise EBvXmlError.Create('Invalid XML attribute name');
end;

{----------------------------------------------------------------------------------------------------------------------}
function XmlClassName(const aClass: TClass): string;
begin
  Result := aClass.ClassName;

  if Length(Result) > 1 then
    if (Result[1] = 'T') and CharInSet(Result[2], ['A'..'Z']) then
      Delete(Result, 1, 1);
end;

{----------------------------------------------------------------------------------------------------------------------}
function IsXmlNestedProperty(const aProperty: TRttiProperty): boolean;
begin
  Result := false;

  if not (aProperty.Visibility in [mvPublic, mvPublished]) then exit;
  if not aProperty.IsReadable then exit;
  if not Assigned(aProperty.PropertyType) then exit;

  Result := aProperty.PropertyType.TypeKind = tkClass;
end;

{----------------------------------------------------------------------------------------------------------------------}
function FindXmlObjectElement(const aElement: IBvElement; const aName: string): IBvElement;
begin
  var matches := aElement.FindElems(aName);

  if matches.Count > 1 then
    raise EBvXmlError.CreateFmt('Multiple elements found for object property "%s"', [aName]);

  if matches.Count = 0 then exit(nil);

  Result := matches[0];
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure MapXmlGraph(
  const aElement: IBvElement;
  const aObject: TObject;
  const aMode: TXmlSource;
  const aReadFromXml: boolean;
  const aHint: TXmlHint = xhError);
begin
  if not Assigned(aElement) then
    raise EArgumentNilException.Create('aElement');

  if not Assigned(aObject) then
    raise EArgumentNilException.Create('aObject');

  var scope: TScope;
  var path := scope.Owns(TList<TObject>.Create);

  var context := TRttiContext.Create;

  try
    MapXmlObject(aElement, aObject, context, path, aMode, aReadFromXml, aHint);
  finally
    context.Free;
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure ReadXmlObjectList(
  const aElement: IBvElement;
  const aList: TObject;
  const aListType: TRttiType;
  var aContext: TRttiContext;
  const aPath: TList<TObject>;
  const aMode: TXmlSource;
  const aHint: TXmlHint);
begin
  var ownsObjects := aListType.GetProperty('OwnsObjects');
  var items := aListType.GetIndexedProperty('Items');
  var count := aListType.GetProperty('Count');
  var addMethod := aListType.GetMethod('Add');
  var clearMethod := aListType.GetMethod('Clear');

  if not Assigned(ownsObjects) or
     not Assigned(items) or
     not Assigned(count) or
     not Assigned(addMethod) or
     not Assigned(clearMethod) then
    raise EBvXmlError.Create('Incomplete object list RTTI');

  if not ownsObjects.GetValue(aList).AsBoolean then
    raise EBvXmlError.Create('Collection deserialization requires an owning object list');

  if not (items.PropertyType is TRttiInstanceType) then
    raise EBvXmlError.Create('Invalid collection item type');

  if Trim(aElement.Value) <> '' then
    raise EBvXmlError.Create('Unexpected text in collection element');

  var itemType := TRttiInstanceType(items.PropertyType);
  var elements := aElement.Elems;

  if elements.Count > 0 then
  begin
    var itemName := elements[0].Name;

    for var element in elements do
      if element.Name <> itemName then
        raise EBvXmlError.CreateFmt('Unexpected collection element "%s"; expected "%s"', [element.Name, itemName]);
  end;

  // An explicitly empty collection clears the destination.
  if elements.Count = 0 then
  begin
    clearMethod.Invoke(aList, []);
    exit;
  end;

  var constructorMethod := TReflection.FindConstructor(itemType);

  if not Assigned(constructorMethod) then
    raise EBvXmlError.CreateFmt('No accessible parameterless constructor found for "%s"', [itemType.Name]);

  var staged: TArray<TObject>;
  SetLength(staged, elements.Count);

  try
    // Construct and populate before modifying the destination.
    for var i := 0 to Pred(elements.Count) do
    begin
      staged[i] := constructorMethod.Invoke(itemType.MetaclassType, []).AsObject;

      if not Assigned(staged[i]) then
        raise EBvXmlError.Create('Unable to construct collection item');

      MapXmlObject(elements[i], staged[i], aContext, aPath, aMode, true, aHint)
    end;

    clearMethod.Invoke(aList, []);

    // Transfer ownership to the destination collection.
    for var i := 0 to High(staged) do
    begin
      var argument: TValue;
      var index := NativeInt(count.GetValue(aList).AsOrdinal);

      TValue.Make(@staged[i], itemType.Handle, argument);

      try
        addMethod.Invoke(aList, [argument]);
        staged[i] := nil;
      except
        // Add may have inserted the item before a notification raised.
        if count.GetValue(aList).AsOrdinal = index + 1 then
          if items.GetValue(aList, [TValue.From<NativeInt>(index)]).AsObject = staged[i] then
            staged[i] := nil;

        raise;
      end;
    end;
  finally
    // Release objects whose ownership was not transferred.
    for var item in staged do
      item.Free;
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure WriteXmlObjectList(
  const aElement: IBvElement;
  const aList: TObject;
  const aListType: TRttiType;
  var aContext: TRttiContext;
  const aPath: TList<TObject>;
  const aMode: TXmlSource);
begin
  var items := aListType.GetIndexedProperty('Items');
  var count := aListType.GetProperty('Count');

  if not Assigned(items) or not Assigned(count) then
    raise EBvXmlError.Create('Incomplete object list RTTI');

  if not (items.PropertyType is TRttiInstanceType) then
    raise EBvXmlError.Create('Invalid collection item type');

  var itemType := TRttiInstanceType(items.PropertyType);

  var itemName := XmlClassName(itemType.MetaclassType);
  var itemSource := xsElements;

  ResolveXmlMetadata(itemType, itemName, itemSource);

  if itemSource <> xsElements then
    raise EBvXmlError.CreateFmt(
      'Collection item "%s" must be an XML element',
      [itemName]);

  var staged: TArray<IBvElement>;
  SetLength(staged, NativeInt(count.GetValue(aList).AsOrdinal));

  for var i: NativeInt := 0 to High(staged) do
  begin
    var item := items.GetValue(
      aList, [TValue.From<NativeInt>(i)]).AsObject;

    if not Assigned(item) then
      raise EBvXmlError.Create('Cannot serialize a nil collection item');

    if item.ClassType <> itemType.MetaclassType then
      raise EBvXmlError.Create('Polymorphic collection items are not supported');

    staged[i] := TBvElement.Create(itemName);

    MapXmlObject(staged[i], item, aContext, aPath, aMode, false);
  end;

  // Replace the existing XML content only after mapping succeeds.
  aElement.ClearContent;

  for var element in staged do
    aElement.AddElem(element);
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure MapXmlObject(
  const aElement: IBvElement;
  const aObject: TObject;
  var aContext: TRttiContext;
  const aPath: TList<TObject>;
  const aMode: TXmlSource;
  const aReadFromXml: boolean;
  const aHint: TXmlHint = xhError);
begin
  if aPath.IndexOf(aObject) >= 0 then
    raise EBvXmlError.Create('Circular object reference detected');

  if aPath.Count >= 256 then
    raise EBvXmlError.Create('Maximum object mapping depth exceeded');

  aPath.Add(aObject);

  try
    var rttiType := aContext.GetType(aObject.ClassType);

    var listType := TReflection.FindType(
      rttiType,
      function(const aType: TRttiType): boolean
      begin
        Result := aType.QualifiedName.StartsWith('System.Generics.Collections.TObjectList<');
      end);

    if Assigned(listType) then
    begin
      if aReadFromXml then
        ReadXmlObjectList(aElement, aObject, listType, aContext, aPath, aMode, aHint)
      else
        WriteXmlObjectList(aElement, aObject, listType, aContext, aPath, aMode);

      exit;
    end;

    if not Assigned(rttiType) then
      raise EBvXmlError.Create('Object RTTI unavailable');

    if Length(rttiType.GetIndexedProperties) > 0 then
      raise EBvXmlError.Create('Indexed object mapping is not yet supported');

    // Map the scalar properties.

    if aReadFromXml then
      TXml.MapToInstance(aElement, Pointer(aObject), PTypeInfo(aObject.ClassInfo), aMode, true, aHint)
    else
      TXml.MapFromInstance(Pointer(aObject), PTypeInfo(aObject.ClassInfo), aElement, aMode, true);

    // Map the nested objects.

    for var prop in rttiType.GetProperties do
    begin
      if not IsXmlNestedProperty(prop) then continue;

      var childName := prop.Name;
      var childSource := xsElements;

      ResolveXmlMetadata(prop, childName, childSource);

      if childSource <> xsElements then
        raise EBvXmlError.CreateFmt('Nested object "%s" must be an XML element', [childName]);

      var child: IBvElement;

      if aReadFromXml then
      begin
        child := FindXmlObjectElement(aElement, childName);

        if not Assigned(child) then continue;
      end;

      var nested := prop.GetValue(aObject).AsObject;

      if not Assigned(nested) then
      begin
        if aReadFromXml then
          raise EBvXmlError.CreateFmt('Nested object "%s" has not been initialized', [prop.Name]);

        continue;
      end;

      if not aReadFromXml then
        child := FindXmlObjectElement(aElement, childName);

      var createChild := not Assigned(child);

      if createChild then
        child := TBvElement.Create(childName);

      MapXmlObject(child, nested, aContext, aPath, aMode, aReadFromXml, aHint);

      if createChild then
        aElement.AddElem(child);
    end;
  finally
    aPath.Delete(Pred(aPath.Count));
  end;
end;

{$endregion}

{$region 'TBvMapper'}

{----------------------------------------------------------------------------------------------------------------------}
function TBvMappedMember.GetValue(const aInstance: Pointer): TValue;
begin
  if Assigned(PropertyInfo) then
    Result := PropertyInfo.GetValue(aInstance)
  else
    Result := FieldInfo.GetValue(aInstance);
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TBvMappedMember.SetValue(
  const aInstance: Pointer;
  const aValue: TValue);
begin
  if Assigned(PropertyInfo) then
    PropertyInfo.SetValue(aInstance, aValue)
  else
    FieldInfo.SetValue(aInstance, aValue);
end;

{$endregion}

{$region 'TBvEntry'}

{----------------------------------------------------------------------------------------------------------------------}
function TBvEntry.ResolveRoot(const aName: string; const aCreate: boolean): IBvElement;
begin
  if Assigned(fRoot) then
  begin
    if fRoot.Name <> aName then
      raise EBvXmlError.CreateFmt('Root element "%s" already exists', [fRoot.Name]);

    exit(fRoot);
  end;

  if not aCreate then
    raise EBvXmlError.CreateFmt('Root element "%s" not found', [aName]);

  fRoot := TBvElement.Create(aName);

  Result := fRoot;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TBvEntry.MethodMissing(const aInvocation: TDynamicInvocation): Variant;
begin
  var name := aInvocation.Name;
  var root: IBvElement;

  case aInvocation.Hint of
    ivPropertySetValue:
      case aInvocation.ArgCount of
        1:
        begin
          var value := XmlDynamicValue(aInvocation.Args[0]);

          root := ResolveRoot(name, true);
          root.Value := value;

          exit(Unassigned);
        end;

        2:
        begin
          var attr  := XmlDynamicAttrName(aInvocation.Args[0]);
          var value := XmlDynamicValue(aInvocation.Args[1]);

          root := ResolveRoot(name, true);
          root[attr] := value;

          exit(Unassigned);
        end;
      end;

    ivPropertyGet, ivMethod:
      case aInvocation.ArgCount of
        0:
        begin
          root := ResolveRoot(name, true);

          exit(root.AsDynamic);
        end;

        1:
        begin
          root := ResolveRoot(name, false);

          exit(root[VarToStr(aInvocation.Args[0])]);
        end;
      end;
  end;

  Result := inherited MethodMissing(aInvocation);
end;

{$endregion}

{$region 'TXml'}

{----------------------------------------------------------------------------------------------------------------------}
class function TXml.DecodeEntities(const aValue: string): string;
begin
  if not IsValidText(aValue) then
    raise EBvXmlError.Create('Invalid XML character');

  var entityStart := Pos('&', aValue);

  if entityStart = 0 then
    exit(aValue);

  var builder := TStringBuilder.Create(Length(aValue));

  try
    var start := 1;

    while entityStart > 0 do
    begin
      if entityStart > start then
        builder.Append(Copy(aValue, start, entityStart - start));

      var entityEnd := Pos(';', aValue, Succ(entityStart));

      if entityEnd = 0 then
        raise EBvXmlError.Create('Unterminated XML entity');

      var entity := Copy(aValue, Succ(entityStart), entityEnd - entityStart - 1);

      builder.Append(DecodeXmlEntity(entity));

      start := Succ(entityEnd);

      entityStart := Pos('&', aValue, start);
    end;

    if start <= Length(aValue) then
      builder.Append(Copy(aValue, start, MaxInt));

    Result := builder.ToString;
  finally
    builder.Free;
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TXml.EscapeAttr(const aValue: string): string;
begin
  Result := EscapeXml(aValue, true);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TXml.EscapeText(const aValue: string): string;
begin
  Result := EscapeXml(aValue, false);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TXml.IsValidName(const aName: string): boolean;
var
  value: integer;
begin
  var cursor := TTextCursor.From(aName);

  if not cursor.TryReadCodePoint(value) then exit(false);
  if not IsXmlNameStart(value) then exit(false);

  while not cursor.AtEnd do
  begin
    if not cursor.TryReadCodePoint(value) then exit(false);
    if not IsXmlNameChar(value) then exit(false);
  end;

  Result := true;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TXml.IsValidText(const aValue: string): boolean;
var
  value: integer;
begin
  var cursor := TTextCursor.From(aValue);

  while not cursor.AtEnd do
  begin
    if not cursor.TryReadCodePoint(value) then exit(false);
    if not IsXmlChar(value) then exit(false);
  end;

  Result := true;
end;

{----------------------------------------------------------------------------------------------------------------------}
class procedure TXml.MapToInstance(
  const aElement: IBvElement;
  const aInstance: Pointer;
  const aType: PTypeInfo;
  const aSource: TXmlSource;
  const aIgnoreClassProperties: boolean;
  const aHint: TXmlHint);
begin
  if not Assigned(aElement) then
    raise EArgumentNilException.Create('aElement');

  if not (aSource in [xsAttributes, xsElements, xsAuto]) then
    raise EArgumentOutOfRangeException.Create('Invalid XML mapping source');

  if not (aHint in [xhAttribute, xhElement, xhError]) then
    raise EArgumentOutOfRangeException.Create('Invalid XML mapping hint');

  var context := TRttiContext.Create;

  try
    var rttiType := context.GetType(aType);

    if not Assigned(rttiType) then
      raise EBvXmlError.Create('Mapping RTTI unavailable');

    var members := GetXmlMappedMembers(rttiType, aIgnoreClassProperties);

    var pending: TArray<TBvMappedAssignment>;

    SetLength(pending, Length(members));

    var count := 0;

    // Prepare and validate all assignments.

    for var member in members do
    begin
      var found := ReadXmlMappingText(aElement, member.Name, aSource, aHint);

      var text: string;

      if not found.TryGetValue(text) then continue;

      CheckXmlMappedType(member);

      var converted := TValueInterop.ToValue(
        text,
        member.ValueType,
        vcmCoerce);

      var value: TValue;

      if not converted.TryGetValue(value) then
        raise EBvXmlError.CreateFmt('Cannot convert XML value for member "%s"', [member.Name]);

      pending[count].Member := member;
      pending[count].Value := value;

      Inc(count);
    end;

    // Apply the validated assignments.

    for var i := 0 to Pred(count) do
      pending[i].Member.SetValue(aInstance, pending[i].Value);
  finally
    context.Free;
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
class procedure TXml.MapFromInstance(
  const aInstance: Pointer;
  const aType: PTypeInfo;
  const aElement: IBvElement;
  const aTarget: TXmlSource;
  const aIgnoreClassProperties: boolean);
begin
  if not Assigned(aElement) then
    raise EArgumentNilException.Create('aElement');

  if not (aTarget in [xsAttributes, xsElements]) then
    raise EArgumentOutOfRangeException.Create('Invalid XML mapping target');

  var context := TRttiContext.Create;

  try
    var rttiType := context.GetType(aType);

    if not Assigned(rttiType) then
      raise EBvXmlError.Create('Mapping RTTI unavailable');

    var members := GetXmlMappedMembers(rttiType, aIgnoreClassProperties, aTarget);

    var pending: TArray<TBvMappedText>;

    SetLength(pending, Length(members));

    // Prepare and validate all XML values.

    for var i := 0 to Pred(Length(members)) do
    begin
      var member := members[i];

      CheckXmlMappedType(member);

      var encoded := TValueInterop.ToText(member.GetValue(aInstance));

      var text: string;

      if not encoded.TryGetValue(text) then
        raise EBvXmlError.CreateFmt('Cannot convert member "%s" to text', [member.Name]);

      if not IsValidName(member.Name) then
        raise EBvXmlError.CreateFmt('Invalid XML name for member "%s"', [member.Name]);

      if not IsValidText(text) then
        raise EBvXmlError.CreateFmt('Invalid XML value for member "%s"', [member.Name]);

      if member.Source = xsElements then
        ReadXmlMappingText(aElement, member.Name, xsElements);

      pending[i].Name := member.Name;
      pending[i].Text := text;
      pending[i].Source := member.Source;
    end;

    // Apply the validated XML values.

    for var item in pending do
    begin
      case item.Source of
        xsAttributes:
          aElement.SetAttribute(item.Name, item.Text);

        xsElements:
          aElement.SetElem(item.Name, item.Text);
      end;
    end;

  finally
    context.Free;
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
class procedure TXml.MapTo<T>(const aElement: IBvElement; var aTarget: T; const aSource: TXmlSource; const aHint: TXmlHint);
begin
  MapToInstance(aElement, @aTarget, TypeInfo(T), aSource, false, aHint);
end;

{----------------------------------------------------------------------------------------------------------------------}
class procedure TXml.MapFrom<T>(const aSource: T; const aElement: IBvElement; const aTarget: TXmlSource);
begin
  MapFromInstance(@aSource, TypeInfo(T), aElement, aTarget);
end;

{----------------------------------------------------------------------------------------------------------------------}
class procedure TXml.ToObject(const aElement: IBvElement; const aTarget: TObject; const aSource: TXmlSource; const aHint: TXmlHint);
begin
  TXmlMapper.MapTo(aElement, aTarget, aSource, aHint);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TXml.ToObject<T>(const aElement: IBvElement; const aSource: TXmlSource; const aHint: TXmlHint): T;
begin
  if not Assigned(aElement) then
    raise EArgumentNilException.Create('aElement');

  Result := T.Create;

  try
    ToObject(aElement, Result, aSource, aHint);
  except
    Result.Free;
    raise;
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TXml.ToXml(const aSource: TObject; const aName: string; const aTarget: TXmlSource): IBvElement;
begin
  Result := TBvElement.Create(aName);

  ToXml(aSource, Result, aTarget);
end;

{----------------------------------------------------------------------------------------------------------------------}
class procedure TXml.ToXml(const aSource: TObject; const aElement: IBvElement; const aTarget: TXmlSource);
begin
  TXmlMapper.MapFrom(aSource, aElement, aTarget);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TXml.ToXml(const aSource: TObject): IBvElement;
begin
  if not Assigned(aSource) then
    raise EBvXmlError.Create('Cannot serialize a nil object');

  var context := TRttiContext.Create;

  try
    var name := XmlClassName(aSource.ClassType);
    var source := xsElements;

    ResolveXmlMetadata(context.GetType(aSource.ClassType), name, source);

    if source <> xsElements then
      raise EBvXmlError.Create('The XML root must be an element');

    Result := ToXml(aSource, name, xsElements);
  finally
    context.Free;
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TXml.New: TDynamic;
begin
  var receiver: IInterface := TBvEntry.Create;

  Result := (receiver as TBvEntry).AsDynamic;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TXml.New(const aName: string): TDynamic;
begin
  var element: IBvElement := TBvElement.Create(aName);

  Result := element.AsDynamic;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TXml.Parse(const aXml: string; const aMaxDepth: integer): TResult<IBvElement>;
begin
  try
    var parser := TBvParser.Create(aXml, aMaxDepth);

    try
      Result := TResult<IBvElement>.Ok(parser.Parse);
    finally
      parser.Free;
    end;
  except
    on e: EBvXmlError do
      Result := TResult<IBvElement>.Err(e.Message);
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TXml.ParseFile(const aPath: string; const aMaxDepth: integer): TResult<IBvElement>;
begin
  if not TFile.Exists(aPath) then
  begin
    Result.SetErr('File does not exist: ' + aPath);
    exit;
  end;

  var xml := TFile.ReadAllText(aPath);

  Result := Parse(xml, aMaxDepth);
end;

{$endregion}

{$region 'TBvContent'}

{----------------------------------------------------------------------------------------------------------------------}
class function TBvContent.FromElement(const aElement: IBvElement): TBvContent;
begin
  Result.fKind := xckElement;
  Result.fText := '';
  Result.fElement := aElement;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TBvContent.FromText(const aValue: string): TBvContent;
begin
  Result.fKind := xckText;
  Result.fText := aValue;
  Result.fElement := nil;
end;

{$endregion}

{$region 'TBvElement'}

{----------------------------------------------------------------------------------------------------------------------}
constructor TBvElement.Create(const aName, aValue: string);
begin
  inherited Create;

  if not TXml.IsValidName(aName) then
    raise EBvXmlError.CreateFmt('Invalid XML element name: "%s"', [aName]);

  fName := aName;

  SetValue(aValue);
end;

{----------------------------------------------------------------------------------------------------------------------}
destructor TBvElement.Destroy;
begin
  try
    ClearContent;
  finally
    fAttributes.Free;

    inherited;
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TBvElement.GetName: string;
begin
  Result := fName;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TBvElement.GetAttrCount: integer;
begin
  if not Assigned(fAttributes) then exit(0);

  Result := fAttributes.Count;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TBvElement.GetContentCount: integer;
begin
  if not Assigned(fContent) then exit(0);

  Result := fContent.Count;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TBvElement.AttrIndexOf(const aName: string): integer;
begin
  if Assigned(fAttributes) then
    for var i := 0 to Pred(fAttributes.Count) do
      if fAttributes[i].Name = aName then exit(i);

  Result := -1;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TBvElement.FindAttr(const aName: string): TOption<string>;
begin
  var index := AttrIndexOf(aName);

  if index = -1 then exit(TOption<string>.None);

  Result := TOption<string>.Some(fAttributes[index].Value);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TBvElement.HasAttr(const aName: string): boolean;
begin
  Result := AttrIndexOf(aName) <> -1;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TBvElement.GetAttribute(const aName: string): string;
begin
  var index := AttrIndexOf(aName);

  if index = -1 then
    raise EBvXmlError.CreateFmt('Attribute "%s" not found', [aName]);

  Result := fAttributes[index].Value;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TBvElement.SetAttribute(const aName, aValue: string);
begin
  if not TXml.IsValidName(aName) then
    raise EBvXmlError.CreateFmt('Invalid XML attribute name: "%s"', [aName]);

  if not TXml.IsValidText(aValue) then
    raise EBvXmlError.CreateFmt('Invalid XML attribute value: "%s"', [aName]);

  var attr: TBvAttribute;

  attr.Name := aName;
  attr.Value := aValue;

  var index := AttrIndexOf(aName);

  if index <> -1 then
  begin
    fAttributes[index] := attr;
    exit;
  end;

  if not Assigned(fAttributes) then
    fAttributes := TList<TBvAttribute>.Create;

  fAttributes.Add(attr);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TBvElement.AttrAt(const aIndex: integer): TBvAttribute;
begin
  if (aIndex < 0) or (aIndex >= AttrCount) then
    raise EArgumentOutOfRangeException.Create('Invalid attribute index');

  Result := fAttributes[aIndex];
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TBvElement.AppendText(const aValue: string);
begin
  if Length(aValue) = 0 then exit;

  if not TXml.IsValidText(aValue) then
    raise EBvXmlError.Create('Invalid XML character data');

  if not Assigned(fContent) then
    fContent := TList<TBvContent>.Create;

  fContent.Add(TBvContent.FromText(aValue));
end;

{----------------------------------------------------------------------------------------------------------------------}
function TBvElement.MethodMissing(const aInvocation: TDynamicInvocation): Variant;
begin
  var name := aInvocation.Name;
  var child: IBvElement;

  case aInvocation.Hint of
    ivPropertySetValue:
      case aInvocation.ArgCount of
        1:
        begin
          SetElem(name, VarToStr(aInvocation.Args[0]));

          exit(Unassigned);
        end;

        2:
        begin
          var attr  := XmlDynamicAttrName(aInvocation.Args[0]);
          var value := XmlDynamicValue(aInvocation.Args[1]);

          if name = 'Attr' then
            SetAttribute(attr, value)
          else
          begin
            child := Elem(name);
            child[attr] := value;
          end;

          exit(Unassigned);
        end;
      end;

    ivPropertyGet, ivMethod:
      case aInvocation.ArgCount of
        0:
        begin
          if name = 'AsXml' then exit(AsXml);

          if name = 'AsPrettyXml' then exit(AsPrettyXml);

          child := Elem(name);

          exit(child.AsDynamic);
        end;

        1:
        begin
          var attr := VarToStr(aInvocation.Args[0]);

          if name = 'Attr' then
            exit(GetAttribute(attr));

          var found := FindElem(name);

          if not found.TryGetValue(child) then
            raise EBvXmlError.CreateFmt('Element "%s" not found', [name]);

          exit(child[attr]);
        end;
      end;
  end;

  Result := inherited MethodMissing(aInvocation);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TBvElement.ContentAt(const aIndex: integer): TBvContent;
begin
  if (aIndex < 0) or (aIndex >= ContentCount) then
    raise EArgumentOutOfRangeException.Create('Invalid content index');

  Result := fContent[aIndex];
end;

{----------------------------------------------------------------------------------------------------------------------}
function TBvElement.GetParent: IBvElement;
begin
  if not Assigned(fParent) then exit(nil);

  Result := fParent;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TBvElement.GetElemCount: integer;
begin
  Result := fElemCount;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TBvElement.ElemContentIndex(const aIndex: integer): integer;
begin
  if (aIndex < 0) or (aIndex >= fElemCount) then
    raise EArgumentOutOfRangeException.Create('Invalid element index');

  var index := aIndex;

  for var i := 0 to Pred(fContent.Count) do
  begin
    if fContent[i].Kind <> xckElement then continue;

    if index = 0 then exit(i);

    Dec(index);
  end;

  raise EBvXmlError.Create('Invalid element content state');
end;

{----------------------------------------------------------------------------------------------------------------------}
function TBvElement.ElemAt(const aIndex: integer): IBvElement;
begin
  var index := ElemContentIndex(aIndex);

  Result := fContent[index].Element;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TBvElement.Elem(const aName: string): IBvElement;
begin
  var found := FindElem(aName);

  if found.TryGetValue(Result) then exit;

  var child: IBvElement := TBvElement.Create(aName);

  AddElem(child);

  Result := child;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TBvElement.SetElem(const aName, aValue: string);
begin
  var found := FindElem(aName);
  var child: IBvElement;

  if found.TryGetValue(child) then
    child.Value := aValue
  else
  begin
    child := TBvElement.Create(aName, aValue);

    AddElem(child);
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TBvElement.FindElems(const aName: string): TSequence<IBvElement>;
begin
  Result := Default(TSequence<IBvElement>);

  if fElemCount = 0 then exit;

  var count := 0;

  for var content in fContent do
  begin
    if content.Kind <> xckElement then continue;

    if content.Element.Name = aName then
      Inc(count);
  end;

  if count = 0 then exit;

  var items: TArray<IBvElement>;

  SetLength(items, count);

  var index := 0;

  for var content in fContent do
  begin
    if content.Kind <> xckElement then continue;

    if content.Element.Name = aName then
    begin
      items[index] := content.Element;

      Inc(index);
    end;
  end;

  Result := TSequence<IBvElement>.From(items);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TBvElement.FindPaths(const aPath: array of string): TSequence<IBvElement>;
begin
  var receiver: IBvElement := Self;

  var scope: TScope;
  var current := scope.Owns(TList<IBvElement>.Create);
  var next := scope.Owns(TList<IBvElement>.Create);

  current.Add(receiver);

  for var name in aPath do
  begin
    next.Clear;

    for var element in current do
      for var child in element.FindElems(name) do
        next.Add(child);

    if next.Count = 0 then
      exit(Default(TSequence<IBvElement>));

    var temp := current;
    current := next;
    next := temp;
  end;

  Result := TSequence<IBvElement>.From(current.ToArray);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TBvElement.FindPath(const aPath: array of string): TOption<IBvElement>;
begin
  Result := Default(TOption<IBvElement>);

  for var element in FindPaths(aPath) do
    exit(TOption<IBvElement>.Some(element));
end;

{----------------------------------------------------------------------------------------------------------------------}
function TBvElement.Elems: TSequence<IBvElement>;
begin
  Result := Default(TSequence<IBvElement>);

  if fElemCount = 0 then exit;

  var items: TArray<IBvElement>;

  SetLength(items, fElemCount);

  var index := 0;

  for var content in fContent do
  begin
    if content.Kind <> xckElement then continue;

    items[index] := content.Element;

    Inc(index);
  end;

  Result := TSequence<IBvElement>.From(items);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TBvElement.Descendants(const aPredicate: TConstPredicate<IBvElement>): TSequence<IBvElement>;
begin
  Result := Default(TSequence<IBvElement>);

  if fElemCount = 0 then exit;

  var receiver: IBvElement := Self;
  var scope: TScope;

  var stack := scope.Owns(TStack<IBvElement>.Create);
  var items := scope.Owns(TList<IBvElement>.Create);

  stack.Push(receiver);

  while stack.Count > 0 do
  begin
    var element := stack.Pop;

    if element <> receiver then
      if not Assigned(aPredicate) or aPredicate(element) then
        items.Add(element);

    for var i := Pred(element.ContentCount) downto 0 do
    begin
      var content := element.ContentAt(i);

      if content.Kind = xckElement then
        stack.Push(content.Element);
    end;
  end;

  Result := TSequence<IBvElement>.From(items.ToArray);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TBvElement.Descendants: TSequence<IBvElement>;
begin
  Result := Descendants(TConstPredicate<IBvElement>(nil));
end;

{----------------------------------------------------------------------------------------------------------------------}
function TBvElement.Descendants(const aName: string): TSequence<IBvElement>;
begin
  Result := Descendants(aName, nil);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TBvElement.Descendants(const aName: string; const aPredicate: TConstPredicate<IBvElement>): TSequence<IBvElement>;
begin
  Result := Descendants(
    function(const aElem: IBvElement): boolean
    begin
      Result := aElem.Name = aName;

      if Result and Assigned(aPredicate) then
        Result := aPredicate(aElem);
    end);
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TBvElement.AddElem(const aElement: IBvElement);
begin
  // Retain the child throughout validation and insertion.
  var childRef: IBvElement := aElement;

  if not Assigned(childRef) then
    raise EArgumentNilException.Create('aElement');

  if not (childRef is TBvElement) then
    raise EBvXmlError.Create('Unsupported XML element implementation');

  var child := childRef as TBvElement;

  if Assigned(child.fParent) then
    raise EBvXmlError.Create('Element already has a parent');

  // Prevent self-insertion and ancestor cycles.
  var ancestor := Self;

  while Assigned(ancestor) do
  begin
    if ancestor = child then
      raise EBvXmlError.Create('Cyclic XML element relationship');

    ancestor := ancestor.fParent;
  end;

  if not Assigned(fContent) then
    fContent := TList<TBvContent>.Create;

  fContent.Add(TBvContent.FromElement(childRef));

  // Establish the parent relationship only after insertion succeeds.
  child.fParent := Self;

  Inc(fElemCount);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TBvElement.DetachElemAt(const aIndex: integer): IBvElement;
begin
  var index := ElemContentIndex(aIndex);

  var childRef: IBvElement := fContent[index].Element;
  var child := childRef as TBvElement;

  child.fParent := nil;

  fContent.Delete(index);

  Dec(fElemCount);

  Result := childRef;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TBvElement.ClearContent;
begin
  if not Assigned(fContent) then exit;

  var content := fContent;

  fContent := nil;
  fElemCount := 0;

  try
    for var i := 0 to Pred(content.Count) do
    begin
      if content[i].Kind <> xckElement then continue;

      var child := content[i].Element as TBvElement;

      child.fParent := nil;
    end;
  finally
    content.Free;
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TBvElement.GetValue: string;
var
  builder: TStringBuilder;
begin
  Result := '';

  if not Assigned(fContent) then exit;

  builder := nil;

  try
    for var item in fContent do
    begin
      if item.Kind <> xckText then continue;

      if Result = '' then
        Result := item.Text
      else
      begin
        if not Assigned(builder) then
        begin
          builder := TStringBuilder.Create;
          builder.Append(Result);
        end;

        builder.Append(item.Text);
      end;
    end;

    if Assigned(builder) then
      Result := builder.ToString;
  finally
    builder.Free;
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TBvElement.SetValue(const aValue: string);
begin
  if not TXml.IsValidText(aValue) then
    raise EBvXmlError.Create('Invalid XML character data');

  // Common case: a leaf element containing only text.
  if fElemCount = 0 then
  begin
    if Length(aValue) = 0 then
    begin
      FreeAndNil(fContent);
      exit;
    end;

    if not Assigned(fContent) then
      fContent := TList<TBvContent>.Create
    else
      fContent.Clear;

    fContent.Add(TBvContent.FromText(aValue));
    exit;
  end;

  // Preserve child elements, replacing only direct text content.
  var replacement := TList<TBvContent>.Create;

  try
    replacement.Capacity := fElemCount + Ord(Length(aValue) > 0);

    if Length(aValue) > 0 then
      replacement.Add(TBvContent.FromText(aValue));

    for var item in fContent do
      if item.Kind = xckElement then
        replacement.Add(item);

    var previous := fContent;

    fContent := replacement;
    replacement := nil;

    previous.Free;
  finally
    replacement.Free;
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TBvElement.FindElem(const aName: string): TOption<IBvElement>;
begin
  if Assigned(fContent) then
  begin
    for var item in fContent do
    begin
      if item.Kind <> xckElement then continue;

      if item.Element.Name = aName then
      begin
        Result.SetSome(item.Element);
        exit;
      end;
    end;
  end;

  Result.SetNone;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TBvElement.FindElem(const aPredicate: TConstPredicate<IBvElement>): TOption<IBvElement>;
begin
  if Assigned(fContent) then
  begin
    for var item in fContent do
    begin
      if item.Kind <> xckElement then continue;

      if aPredicate(item.Element) then
      begin
        Result.SetSome(item.Element);
        exit;
      end;
    end;
  end;

  Result.SetNone;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TBvElement.FindScalar(const aName: string): TOption<string>;
begin
  Result := FindAttr(aName);

  if Result.IsSome then exit;

  var element := FindElem(aName);

  if element.IsSome then
    Result := TOption<string>.Some(element.Value.Value);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TBvElement.HasElem(const aName: string): boolean;
begin
  Result := FindElem(aName).IsSome;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TBvElement.RemoveAttr(const aName: string): boolean;
begin
  var index := AttrIndexOf(aName);

  if index < 0 then
    exit(false);

  fAttributes.Delete(index);

  if fAttributes.Count = 0 then
    FreeAndNil(fAttributes);

  Result := true;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TBvElement.ClearAttrs;
begin
  FreeAndNil(fAttributes);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TBvElement.E(const aName, aValue: string): IBvElement;
begin
  var receiver: IBvElement := Self;
  var child: IBvElement := TBvElement.Create(aName, aValue);

  receiver.AddElem(child);

  Result := child;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TBvElement.A(const aName, aValue: string): IBvElement;
begin
  var receiver: IBvElement := Self;

  if HasAttr(aName) then
    raise EBvXmlError.CreateFmt('Duplicate attribute "%s"', [aName]);

  SetAttribute(aName, aValue);

  Result := receiver;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TBvElement.Push(const aName, aValue: string): IBvElement;
begin
  var receiver: IBvElement := Self;
  var child: IBvElement := TBvElement.Create(aName, aValue);

  receiver.AddElem(child);

  Result := receiver;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TBvElement.Up: IBvElement;
begin
  Result := GetParent;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TBvElement.MapTo(const aTarget: TObject; const aSource: TXmlSource; const aHint: TXmlHint);
begin
  var receiver: IBvElement := Self;

  TXmlMapper.MapTo(receiver, aTarget, aSource, aHint);
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TBvElement.MapFrom(const aSource: TObject; const aTarget: TXmlSource);
begin
  var receiver: IBvElement := Self;

  TXmlMapper.MapFrom(aSource, receiver, aTarget);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TBvElement.AsXml: string;
begin
  var receiver: IBvElement := Self;

  Result := SerializeXmlElement(receiver, false);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TBvElement.AsPrettyXml: string;
begin
  var receiver: IBvElement := Self;

  Result := SerializeXmlElement(receiver, true);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TBvElement.AsStr: TOption<string>;
begin
  Result := TOption<string>.Some(Value);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TBvElement.AsStr(const aName: string): TOption<string>;
begin
  Result := FindScalar(aName);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TBvElement.AsInt: TOption<integer>;
begin
  Result := TConvert.ToInt(Value);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TBvElement.AsInt(const aName: string): TOption<integer>;
begin
  Result := TOptionOp.Bind<string, integer>(FindScalar(aName), TConvert.ToInt);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TBvElement.AsInt64: TOption<Int64>;
begin
  Result := TConvert.ToInt64(Value);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TBvElement.AsInt64(const aName: string): TOption<Int64>;
begin
  Result := TOptionOp.Bind<string, Int64>(FindScalar(aName), TConvert.ToInt64);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TBvElement.AsDouble: TOption<Double>;
begin
  Result := TConvert.ToDouble(Value);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TBvElement.AsDouble(const aName: string): TOption<Double>;
begin
  Result := TOptionOp.Bind<string, Double>(FindScalar(aName), TConvert.ToDouble);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TBvElement.AsMoney: TOption<Currency>;
begin
  Result := TConvert.ToMoney(Value);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TBvElement.AsMoney(const aName: string): TOption<Currency>;
begin
  Result := TOptionOp.Bind<string, Currency>(
    FindScalar(aName),
    function(const aValue: string): TOption<Currency>
    begin
      Result := TConvert.ToMoney(aValue);
    end);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TBvElement.AsBool: TOption<boolean>;
begin
  Result := TConvert.ToBool(Value);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TBvElement.AsBool(const aName: string): TOption<boolean>;
begin
  Result := TOptionOp.Bind<string, boolean>(FindScalar(aName), TConvert.ToBool);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TBvElement.AsDate: TOption<TDate>;
begin
  Result := TConvert.ToDate(Value);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TBvElement.AsDate(const aName: string): TOption<TDate>;
begin
  Result := TOptionOp.Bind<string, TDate>(FindScalar(aName), TConvert.ToDate);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TBvElement.AsDateTime: TOption<TDateTime>;
begin
  Result := TConvert.ToDateTime(Value);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TBvElement.AsDateTime(const aName: string): TOption<TDateTime>;
begin
  Result := TOptionOp.Bind<string, TDateTime>(FindScalar(aName), TConvert.ToDateTime);
end;

{$endregion}

{$region 'TBvParser'}

{----------------------------------------------------------------------------------------------------------------------}
constructor TBvParser.Create(const aXml: string; const aMaxDepth: integer);
begin
  inherited Create;

  if aMaxDepth < 1 then
    raise EArgumentOutOfRangeException.Create('Invalid maximum XML depth');

  fMaxDepth := aMaxDepth;

  var source := aXml;

  if Pos(#13, source) > 0 then
  begin
    source := StringReplace(source, #13#10, #10, [rfReplaceAll]);
    source := StringReplace(source, #13, #10, [rfReplaceAll]);
  end;

  fCursor := TTextCursor.From(source);
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TBvParser.Fail(const aMessage: string);
begin
  var location := fCursor.Location;

  raise EBvXmlError.CreateFmt('%s (line %d, column %d)', [aMessage, location.Line, location.Column]);
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TBvParser.Expect(const aValue: string);
begin
  if not fCursor.TryConsume(aValue) then
    Fail(Format('Expected "%s"', [aValue]));
end;

{----------------------------------------------------------------------------------------------------------------------}
function TBvParser.Parse: IBvElement;
begin
  if not TXml.IsValidText(fCursor.Source) then
    Fail('Invalid XML character');

  fCursor.TryConsume(#$FEFF);

  var documentStart := fCursor.Position;

  while not fCursor.AtEnd do
  begin
    var atDocumentStart := fCursor.Position = documentStart;

    if fCursor.TryConsume('<!--') then
      ReadComment
    else if fCursor.TryConsume('<![CDATA[') then
      ReadCData
    else if fCursor.TryConsume('<?') then
      ReadProcessingInstruction(atDocumentStart)
    else if fCursor.TryConsume('</') then
      ReadEndElement
    else if fCursor.Matches('<!') then
      Fail('Unsupported XML markup declaration')
    else if fCursor.TryConsume('<') then
      ReadStartElement
    else if Assigned(fCurrent) then
      ReadText
    else
    begin
      SkipWhitespace;

      if not fCursor.AtEnd then
        if not fCursor.Matches('<') then
          Fail('Unexpected text outside root element');
    end;
  end;

  if Assigned(fCurrent) then
    Fail(Format('Unclosed element "%s"', [fCurrent.Name]));

  if not Assigned(fRoot) then
    Fail('Missing root element');

  Result := fRoot;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TBvParser.ReadAttribute(const aElement: IBvElement);
begin
  var name := ReadName;

  if aElement.HasAttr(name) then
    Fail(Format('Duplicate attribute "%s"', [name]));

  SkipWhitespace;

  Expect('=');

  SkipWhitespace;

  var value := ReadAttrValue;

  aElement.SetAttribute(name, value);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TBvParser.ReadAttrValue: string;
begin
  var quote: char;

  if not fCursor.TryPeek(quote) then
    Fail('Expected attribute value');

  if (quote <> '"') and (quote <> '''') then
    Fail('Expected quoted attribute value');

  fCursor.Advance;

  var value := fCursor.ReadUntil(string(quote));

  Expect(string(quote));

  if Pos('<', value) > 0 then
    Fail('Invalid character in attribute value');

  for var i := 1 to Length(value) do
    case value[i] of
      #9, #10, #13:
        value[i] := ' ';
    end;

  try
    Result := TXml.DecodeEntities(value);
  except
    on e: EBvXmlError do
      Fail(e.Message);
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TBvParser.ReadComment;
begin
  fCursor.SkipUntil('--');

  Expect('-->');
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TBvParser.ReadCData;
begin
  if not Assigned(fCurrent) then
    Fail('CDATA outside root element');

  var value := fCursor.ReadUntil(']]>');

  Expect(']]>');

  fCurrent.AppendText(value);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TBvParser.ReadDeclarationValue: string;
begin
  SkipWhitespace;

  Expect('=');

  SkipWhitespace;

  var quote: char;

  if not fCursor.TryPeek(quote) then
    Fail('Expected XML declaration value');

  if (quote <> '"') and (quote <> '''') then
    Fail('Expected quoted XML declaration value');

  fCursor.Advance;

  Result := fCursor.ReadUntil(string(quote));

  Expect(string(quote));
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TBvParser.ReadDeclaration;
begin
  var position := fCursor.Position;

  SkipWhitespace;

  if fCursor.Position = position then
    Fail('Expected XML version');

  Expect('version');

  var version := ReadDeclarationValue;

  if (Length(version) < 3) or (Copy(version, 1, 2) <> '1.') then
    Fail('Unsupported XML version');

  for var i := 3 to Length(version) do
    case version[i] of
      '0'..'9': ;
    else
      Fail('Invalid XML version');
    end;

  var hasEncoding := false;
  var hasStandalone := false;

  while true do
  begin
    position := fCursor.Position;

    SkipWhitespace;

    if fCursor.TryConsume('?>') then
      exit;

    if fCursor.Position = position then
      Fail('Expected whitespace in XML declaration');

    var name := ReadName;
    var value := ReadDeclarationValue;

    if name = 'encoding' then
    begin
      if hasEncoding or hasStandalone then
        Fail('Unexpected XML encoding declaration');

      if not IsXmlEncodingName(value) then
        Fail('Invalid XML encoding name');

      hasEncoding := true;
    end
    else if name = 'standalone' then
    begin
      if hasStandalone then
        Fail('Duplicate standalone declaration');

      if (value <> 'yes') and (value <> 'no') then
        Fail('Invalid standalone declaration');

      hasStandalone := true;
    end
    else
      Fail(Format('Unexpected XML declaration property "%s"', [name]));
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TBvParser.ReadProcessingInstruction(const aAllowDeclaration: boolean);
begin
  var name := ReadName;

  if SameText(name, 'xml') then
  begin
    if (name <> 'xml') or not aAllowDeclaration then
      Fail('Unexpected XML declaration');

    ReadDeclaration;

    exit;
  end;

  if fCursor.TryConsume('?>') then exit;

  var position := fCursor.Position;

  SkipWhitespace;

  if fCursor.Position = position then
    Fail('Expected whitespace after processing instruction target');

  fCursor.SkipUntil('?>');

  Expect('?>');
end;
{----------------------------------------------------------------------------------------------------------------------}
procedure TBvParser.ReadEndElement;
begin
  if not Assigned(fCurrent) then
    Fail('Unexpected closing element');

  var name := ReadName;

  if name <> fCurrent.Name then
    Fail(Format('Expected closing element "%s", found "%s"', [fCurrent.Name, name]));

  SkipWhitespace;

  Expect('>');

  var parent := fCurrent.Parent;

  fCurrent := parent;

  Dec(fDepth);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TBvParser.ReadName: string;
begin
  var start := fCursor.Position;

  var codePoint: integer;
  var width: integer;

  if not fCursor.TryPeekCodePoint(codePoint, width) then
    Fail('Expected XML name');

  if not IsXmlNameStart(codePoint) then
    Fail('Invalid XML name');

  fCursor.Advance(width);

  while fCursor.TryPeekCodePoint(codePoint, width) do
  begin
    if not IsXmlNameChar(codePoint) then break;

    fCursor.Advance(width);
  end;

  Result := fCursor.Extract(start, fCursor.Position - start);
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TBvParser.ReadStartElement;
begin
  if not Assigned(fCurrent) then
    if Assigned(fRoot) then
      Fail('Multiple root elements');

  if fDepth >= fMaxDepth then
    Fail('Maximum XML nesting depth exceeded');

  var name := ReadName;
  var element: IBvElement := TBvElement.Create(name);

  var empty := false;

  while true do
  begin
    var position := fCursor.Position;

    SkipWhitespace;

    if fCursor.TryConsume('/>') then
    begin
      empty := true;
      break;
    end;

    if fCursor.TryConsume('>') then
      break;

    if fCursor.Position = position then
      Fail('Expected whitespace before attribute');

    ReadAttribute(element);
  end;

  if Assigned(fCurrent) then
    fCurrent.AddElem(element)
  else
    fRoot := element;

  if not empty then
  begin
    fCurrent := element;

    Inc(fDepth);
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TBvParser.ReadText;
begin
  var value := fCursor.ReadUntil('<');

  if Pos(']]>', value) > 0 then
    Fail('Invalid character data');

  try
    value := TXml.DecodeEntities(value);

    fCurrent.AppendText(value);
  except
    on e: EBvXmlError do
      Fail(e.Message);
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TBvParser.SkipWhitespace;
begin
  var ch: char;

  while fCursor.TryPeek(ch) do
  begin
    case ch of
      ' ', #9, #10, #13:
        fCursor.Advance;
    else
      break;
    end;
  end;
end;

{$endregion}

{$region 'TXmlMapper'}

{----------------------------------------------------------------------------------------------------------------------}
class procedure TXmlMapper.MapTo(
  const aElement: IBvElement;
  const aTarget: TObject; const aSource: TXmlSource;
  const aHint: TXmlHint);
begin
  MapXmlGraph(aElement, aTarget, aSource, true, aHint);
end;

{----------------------------------------------------------------------------------------------------------------------}
class procedure TXmlMapper.MapFrom(const aSource: TObject; const aElement: IBvElement; const aTarget: TXmlSource);
begin
  MapXmlGraph(aElement, aSource, aTarget, false);
end;

{$endregion}

{ XmlAttribute }

{----------------------------------------------------------------------------------------------------------------------}
constructor XmlAttribute.Create(const aName: string);
begin
  inherited Create;

  fName := aName;
  fSource := xsElements;
end;

{----------------------------------------------------------------------------------------------------------------------}
constructor XmlAttribute.Create(const aSource: TXmlSource);
begin
  inherited Create;

  fName := '';
  fSource := aSource;
end;

{----------------------------------------------------------------------------------------------------------------------}
constructor XmlAttribute.Create(const aName: string; const aSource: TXmlSource);
begin
  inherited Create;

  fName := aName;
  fSource := aSource;
end;

end.
