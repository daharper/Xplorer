{-----------------------------------------------------------------------------------------------------------------------
  Project:     Aptus
  Unit:        Aptus.Collections.Core
  Author:      David Harper
  License:     MIT
  History:     2026-12-17 Initial version 0.1
  Purpose:     Provides foundational collection types and algorithms.
-----------------------------------------------------------------------------------------------------------------------}

unit Aptus.Collections.Core;

interface

uses
  System.SysUtils,
  System.Classes,
  System.Generics.Collections,
  System.Generics.Defaults,
  Aptus.Core;

type
  TCx = class;

  /// <summary>Produces the next value from the current state, returning None to stop.</summary>
  /// <param name="aState">The state to read and update for the next call.</param>
  TUnfoldFunc<S, T> = reference to function(var aState: S): TOption<T>;

  /// <summary>Identifies whether a view refers to an array or a list.</summary>
  TViewSource = (idxArray, idxList);

  /// <summary>Traverses the elements of an array or list view in order.</summary>
  TViewEnumerator<T> = class(TEnumerator<T>)
  strict private
    fPos:    integer;
    fHigh:   integer;
    fArray:  TArray<T>;
    fList:   TList<T>;
    fSource: TViewSource;
  private
    constructor Create(
        aSource: TViewSource;
        const aList: TList<T>;
        const aArray: TArray<T>;
        const aLow,
        aHigh: integer); overload;
  protected
    function DoMoveNext: Boolean; override;

    function DoGetCurrent: T; override;
  end;

  {$region 'TIndex'}

  /// <summary>Provides zero-based, read-only access to a contiguous range of array or list elements.</summary>
  /// <remarks>
  ///   When the view refers to a list, keep the list alive and avoid changing its size while using the view.
  /// </remarks>
  TIndex<T> = record
  private
    fSource: TViewSource;
    fArray: TArray<T>;
    fList: TList<T>;
    fSourceLow: integer;
    fCount: integer;

    function GetItem(const aIndex: integer): T; inline;

    function GetLow: integer; inline;

    function GetHigh: integer; inline;

    function GetIsEmpty: Boolean; inline;

    function GetHasItems: Boolean; inline;
  public
    /// <summary>Returns the number of elements in the view.</summary>
    property Count: integer read fCount;

    /// <summary>Returns zero, the starting index used by this collection.</summary>
    property Low: integer read GetLow;

    /// <summary>Returns the last valid index, or -1 when the collection is empty.</summary>
    property High: integer read GetHigh;

    /// <summary>Returns the element at a zero-based position in the collection.</summary>
    /// <param name="aIndex">The zero-based position to read.</param>
    /// <exception cref="EEnsureError">The index is outside the collection.</exception>
    property Item[const aIndex: integer]: T read GetItem; default;

    /// <summary>Returns True when the collection contains no elements.</summary>
    property IsEmpty: Boolean read GetIsEmpty;

    /// <summary>Returns True when the collection contains at least one element.</summary>
    property HasItems: Boolean read GetHasItems;

    /// <summary>Returns an enumerator for the elements in the represented region.</summary>
    function GetEnumerator: TViewEnumerator<T>; inline;

    /// <summary>Copies the elements into a new array in their current order.</summary>
    function ToArray: TArray<T>;

    /// <summary>Copies the elements into a new list in their current order.</summary>
    /// <remarks>The caller must free the returned list.</remarks>
    function ToList: TList<T>;

    /// <summary>Implicitly converts a dynamic array into an index representing all its elements.</summary>
    /// <param name="aSource">The source to convert.</param>
    class operator Implicit(const aSource: TArray<T>): TIndex<T>;

    /// <summary>Implicitly converts a list into an index representing all its elements.</summary>
    /// <param name="aSource">The list to view.</param>
    class operator Implicit(const aSource: TList<T>): TIndex<T>;

    /// <summary>Implicitly converts an open array into an index representing all its elements.</summary>
    /// <param name="aSource">The source to convert.</param>
    class operator Implicit(const aSource: array of T): TIndex<T>;

    /// <summary>Creates an index representing a contiguous region of a dynamic array.</summary>
    /// <param name="aSource">The dynamic array containing the elements to represent.</param>
    /// <param name="aSourceLow">The zero-based offset of the region within the underlying array.</param>
    /// <param name="aCount">The number of elements in the represented region.</param>
    /// <exception cref="EEnsureError">The specified offset or count is invalid.</exception>
    class function From(const aSource: TArray<T>;
      const aSourceLow, aCount: integer): TIndex<T>; overload; static; inline;

    /// <summary>Creates an index representing a contiguous region of a list.</summary>
    /// <param name="aSource">The list containing the elements to represent.</param>
    /// <param name="aSourceLow">The zero-based offset of the region within the underlying list.</param>
    /// <param name="aCount">The number of elements in the represented region.</param>
    /// <exception cref="EEnsureError">The specified offset or count is invalid.</exception>
    class function From(const aSource: TList<T>;
      const aSourceLow, aCount: integer): TIndex<T>; overload; static; inline;
  end;

  {$endregion}

  {$region 'TSequence'}

  /// <summary>Traverses a sequence from its first element to its last.</summary>
  TSequenceEnumerator<T> = class(TEnumerator<T>)
  private
    fPos:    integer;
    fSource: TArray<T>;
  protected
    function DoMoveNext: Boolean; override;

    function DoGetCurrent: T; override;
  public
    /// <summary>Creates an enumerator over the supplied array.</summary>
    /// <param name="aSource">The elements to process.</param>
    constructor Create(const aSource: TArray<T>);
  end;

  /// <summary>Stores an ordered collection of values for indexed access, queries and transformations.</summary>
  TSequence<T> = record
  private
    fItems: TArray<T>;

    function GetCount: integer; inline;

    function GetItem(const aIndex: integer): T; inline;

    function GetFirst: T; inline;

    function GetLast: T; inline;

    function GetIsEmpty: boolean; inline;

    function GetHasItems: boolean; inline;

    function GetHigh: integer; inline;

    function GetLow: integer; inline;
  public
    /// <summary>Returns the element at a zero-based position in the collection.</summary>
    /// <param name="aIndex">The zero-based position to read.</param>
    /// <exception cref="EEnsureError">The index is outside the collection.</exception>
    property Item[const aIndex: Integer]: T read GetItem; default;

    /// <summary>Returns the number of elements in the sequence.</summary>
    property Count: Integer read GetCount;

    /// <summary>Returns zero, the starting index used by this collection.</summary>
    property Low: integer read GetLow;

    /// <summary>Returns the last valid index, or -1 when the collection is empty.</summary>
    property High: integer read GetHigh;

    /// <summary>Returns the first element of a nonempty collection.</summary>
    /// <exception cref="EEnsureError">The collection is empty.</exception>
    property FirstItem: T read GetFirst;

    /// <summary>Returns the last element of a nonempty collection.</summary>
    /// <exception cref="EEnsureError">The collection is empty.</exception>
    property LastItem: T read GetLast;

    /// <summary>Returns True when the collection contains no elements.</summary>
    property IsEmpty: Boolean read GetIsEmpty;

    /// <summary>Returns True when the collection contains at least one element.</summary>
    property HasItems: boolean read GetHasItems;

    /// <summary>Returns the element at the requested index, or None if the index is out of range.</summary>
    /// <param name="aIndex">The zero-based position to read.</param>
    function ItemAt(const aIndex: Integer): TOption<T>;

    /// <summary>Creates an enumerator that traverses the sequence in source order.</summary>
    function GetEnumerator: TSequenceEnumerator<T>;

    /// <summary>Copies the elements into a new array in their current order.</summary>
    function ToArray: TArray<T>;

    /// <summary>Copies the elements into a new list in their current order.</summary>
    /// <remarks>The caller must free the returned list.</remarks>
    function ToList: TList<T>;

    /// <summary>Returns a read-only indexed view of the same elements without copying them.</summary>
    function ToIndex: TIndex<T>; inline;

    /// <summary>Returns an enumerable that visits the elements in their current order.</summary>
    /// <remarks>The caller must free the returned enumerable.</remarks>
    function ToEnumerable: TEnumerable<T>;

    /// <summary>Returns the array used by the sequence. Changes to its elements affect the sequence.</summary>
    function Share: TArray<T>; inline;

    /// <summary>Replaces the contents of the sequence by sharing the supplied array.</summary>
    /// <param name="aItems">The array to use as the sequence's backing storage.</param>
    procedure Use(const aItems: TArray<T>); inline;

    /// <summary>Creates a detached sequence containing a copy of the source array.</summary>
    /// <param name="aSource">The source to convert.</param>
    class operator Implicit(const aSource: array of T): TSequence<T>; overload;

    /// <summary>Creates a detached sequence containing a copy of the source dynamic array.</summary>
    /// <param name="aSource">The source to convert.</param>
    class operator Implicit(const aSource: TArray<T>): TSequence<T>;

    /// <summary>
    ///   Creates a detached sequence by enumerating the source collection. The source collection is not modified
    ///   or owned.
    /// </summary>
    /// <param name="aSource">The source to convert.</param>
    class operator Implicit(const aSource: TEnumerable<T>): TSequence<T>; overload;

    /// <summary>
    ///   Creates a detached sequence by consuming the remaining elements of the enumerator. The enumerator is
    ///   advanced to exhaustion but is not freed or owned.
    /// </summary>
    /// <param name="aSource">The enumerator to consume.</param>
    /// <remarks>The caller retains ownership of the enumerator.</remarks>
    class operator Implicit(const aSource: TEnumerator<T>): TSequence<T>; overload;

    /// <summary>Copies the sequence elements into a new array.</summary>
    /// <param name="aSource">The source to convert.</param>
    class operator Implicit(const aSource: TSequence<T>): TArray<T>; overload;

    /// <summary>Copies the indexed elements into a new sequence.</summary>
    /// <param name="aSource">The source to convert.</param>
    class operator Implicit(const aSource: TIndex<T>): TSequence<T>; overload;

    /// <summary>Returns a read-only view of the sequence without copying its elements.</summary>
    /// <param name="aSource">The source to convert.</param>
    class operator Implicit(const aSource: TSequence<T>): TIndex<T>; overload;

    /// <summary>Creates a sequence containing a contiguous region of the supplied source.</summary>
    /// <param name="aSource">The indexed source containing the elements to materialise.</param>
    /// <param name="aStartIndex">The zero-based start position. Negative positions count back from the end.</param>
    /// <param name="aLength">The maximum number of elements to include. A nonpositive length selects none.</param>
    class function From(
      const aSource: TIndex<T>;
      const aStartIndex: integer = 0;
      const aLength: integer = MaxInt): TSequence<T>;
      overload; static; inline;

  /// <summary>
  ///   Creates a sequence containing the elements at the specified indices within the supplied source.
  /// </summary>
  /// <param name="aSource">The source from which to copy elements.</param>
  /// <param name="aIndices">
  ///   The zero-based indices of the elements to include, relative to the supplied source.
  /// </param>
  /// <exception cref="EEnsureError">An index is outside the source.</exception>
  class function From(
    const aSource: TIndex<T>;
    const aIndices: array of integer): TSequence<T>;
    overload; static;

    /// <summary>Concatenates two sequences, preserving order and duplicates.</summary>
    class operator Add(const aLeft, aRight: TSequence<T>): TSequence<T>;

    /// <summary>Concatenates two sequences, preserving order and duplicates.</summary>
    class operator Add(const aLeft: TSequence<T>; const aRight: array of T): TSequence<T>;

    /// <summary>Determines whether any element satisfies the predicate.</summary>
    /// <param name="aPredicate">The predicate to evaluate.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Any(const aPredicate: TConstPredicate<T>): boolean; inline;

    /// <summary>Determines whether all elements satisfy the predicate.</summary>
    /// <param name="aPredicate">The predicate to evaluate.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function All(const aPredicate: TConstPredicate<T>): boolean; inline;

    /// <summary>Searches sorted elements and returns the first matching index, or -1 if absent.</summary>
    /// <param name="aItem">The item to search for.</param>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    /// <remarks>The source must already be sorted using the same ordering.</remarks>
    function BinarySearch(const aItem: T; const aComparer: IComparer<T> = nil): integer; inline;

    /// <summary>Applies the function to each element and keeps only results that contain a value.</summary>
    /// <param name="aFunc">Returns a value to keep or None to skip the element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Choose<R>(const aFunc: TConstFunc<T, TOption<R>>): TSequence<R>; inline;

    /// <summary>
    ///   Pairs each element with every element of the other collection and keeps only results that contain a
    ///   value.
    /// </summary>
    /// <param name="aOther">The other collection to process.</param>
    /// <param name="aPredicateMapper">Returns a value for each pair to include, or None to omit the pair.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Combine<U,R>(
      const aOther: TIndex<U>;
      const aPredicateMapper: TConstFunc<T,U,TOption<R>>): TSequence<R>; inline;

    /// <summary>Appends the second collection to the first, preserving order and duplicates.</summary>
    /// <param name="aSource">The sequence to append.</param>
    function Concat(const aSource: TSequence<T>): TSequence<T>; overload; inline;

    /// <summary>Appends the second open array to the first, preserving order and duplicates.</summary>
    /// <param name="aSource">The sequence to append.</param>
    function Concat(const aSource: array of T): TSequence<T>; overload;

    /// <summary>Returns True if any element equals the requested value.</summary>
    /// <param name="aItem">The element to locate.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    function Contains(const aItem: T; const aComparer: IEqualityComparer<T> = nil): boolean; inline;

    /// <summary>Counts the occurrences of a specified value in this collection.</summary>
    /// <param name="aItem">The value to count.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    function CountOf(const aItem: T; const aComparer: IEqualityComparer<T> = nil): integer; inline;

    /// <summary>Counts the elements of this collection that satisfy a predicate.</summary>
    /// <param name="aPredicate">The predicate used to test each element.</param>
    /// <exception cref="EEnsureError">The predicate is nil.</exception>
    function CountWhere(const aPredicate: TConstPredicate<T>): integer; inline;

    /// <summary>Produces the distinct elements not contained in the specified sequence.</summary>
    /// <param name="aSource">The sequence whose elements are excluded.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    function Difference(const aSource: TSequence<T>; const aComparer: IEqualityComparer<T> = nil): TSequence<T>; inline;

    /// <summary>Keeps the first occurrence of each distinct value in source order.</summary>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    function Distinct(const aComparer: IEqualityComparer<T> = nil): TSequence<T>; inline;

    /// <summary>Keeps the first element for each distinct key in source order.</summary>
    /// <param name="aKeySelector">Selects the key for each element.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function DistinctBy<K>(
      const aKeySelector: TConstFunc<T,K>;
      const aComparer: IEqualityComparer<K> = nil): TSequence<T>; inline;

    /// <summary>Determines whether this sequence ends with a specified pattern.</summary>
    /// <param name="aPattern">The suffix to match.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    function EndsWith(const aPattern: TSequence<T>; const aComparer: IEqualityComparer<T> = nil): boolean; inline;

    /// <summary>Determines whether two sequences contain equal elements in the same order.</summary>
    class operator Equal(const aLeft, aRight: TSequence<T>): boolean;

    /// <summary>Evaluates a function against the entire collection and returns the resulting value.</summary>
    /// <param name="aFunc">Computes a result from the entire collection.</param>
    /// <exception cref="EEnsureError">The evaluation function is not assigned.</exception>
    function Evaluate<R>(const aFunc: TConstFunc<TIndex<T>, R>): R; inline;

    /// <summary>Returns the first matching element, or None if no element passes the test.</summary>
    /// <param name="aPredicate">The predicate used to identify a matching element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Find(const aPredicate: TConstPredicate<T>): TOption<T>; inline;

    /// <summary>Returns the index of the first matching element, or -1 if none match.</summary>
    /// <param name="aPredicate">The search predicate.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function FindIndex(const aPredicate: TConstPredicate<T>): integer; inline;

    /// <summary>Returns the first element, or None if the collection is empty.</summary>
    function First: TOption<T>; inline;

    /// <summary>Transforms each element into a collection and joins the results in source order.</summary>
    /// <param name="aFunc">Returns the elements to include for each input.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function FlatMap<R>(const aFunc: TConstFunc<T, TArray<R>>): TSequence<R>; inline;

    /// <summary>Performs the specified action on each element in source order.</summary>
    /// <param name="aAction">The action to perform.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    procedure ForEach(const aAction: TConstProc<T>); inline;

    /// <summary>Computes a result at each position using the index and the complete source view.</summary>
    /// <param name="aFunc">Computes a value from the current position and the indexed source.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function IndexMap<R>(const aFunc: TConstFunc<TIndex<T>, integer, R>): TSequence<R>; overload; inline;

    /// <summary>Returns the first index of the requested value, or -1 if absent.</summary>
    /// <param name="aItem">The element to locate.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    function IndexOf(const aItem: T; const aComparer: IEqualityComparer<T> = nil): integer; inline;

    /// <summary>Produces the distinct elements common to both sequences.</summary>
    /// <param name="aSource">The sequence to intersect with.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    function Intersect(const aSource: TSequence<T>; const aComparer: IEqualityComparer<T> = nil): TSequence<T>; inline;

    /// <summary>Determines whether the elements are ordered according to the specified comparer.</summary>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    function IsSorted(const aComparer: IComparer<T> = nil): boolean; inline;

    /// <summary>Returns the last element, or None if the collection is empty.</summary>
    function Last: TOption<T>; inline;

    /// <summary>Applies a function to each element and returns the results in source order.</summary>
    /// <param name="aFunc">The projection function.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Map<R>(const aFunc: TConstFunc<T, R>): TSequence<R>; overload; inline;

    /// <summary>
    ///   Merges two ordered sources into a single ordered result, preserving all elements from both sources.
    /// </summary>
    /// <param name="aSource">The second ordered source to merge.</param>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    /// <remarks>Both inputs must already be sorted using the same ordering.</remarks>
    function Merge(const aSource: TSequence<T>; const aComparer: IComparer<T> = nil): TSequence<T>; inline;

    /// <summary>Determines whether no element satisfies the predicate.</summary>
    /// <param name="aPredicate">The predicate to evaluate.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function None(const aPredicate: TConstPredicate<T>): boolean; inline;

    /// <summary>Determines whether two sequences differ in length, elements or order.</summary>
    class operator NotEqual(const aLeft, aRight: TSequence<T>): boolean;

    /// <summary>Applies a function to each adjacent pair, starting with the first two elements.</summary>
    /// <param name="aFunc">Combines each element with its successor.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Pairwise<R>(const aFunc: TConstFunc<T,T,R>): TSequence<R>; inline;

    /// <summary>Returns the elements that fail the test, preserving their original order.</summary>
    /// <param name="aPredicate">The rejection predicate.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Reject(const aPredicate: TConstPredicate<T>): TSequence<T>; inline;

    /// <summary>Returns a copy with every occurrence of the specified value replaced.</summary>
    /// <param name="aOldValue">The value to be replaced.</param>
    /// <param name="aNewValue">The replacement value.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    function Replace(
      const aOldValue, aNewValue: T;
      const aComparer: IEqualityComparer<T> = nil): TSequence<T>; inline;

    /// <summary>Returns a copy of the elements in reverse order.</summary>
    function Reverse: TSequence<T>; inline;

    /// <summary>Returns the seed followed by each successive accumulated value.</summary>
    /// <param name="aSeed">The initial accumulator value.</param>
    /// <param name="aFunc">Combines the current accumulator with the next element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Scan<R>(const aSeed: R; const aFunc: TConstFunc<R,T,R>): TSequence<R>; overload; inline;

    /// <summary>Returns each successive accumulated value, starting with the first element.</summary>
    /// <param name="aFunc">Combines the current accumulator with the next element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Scan(const aFunc: TConstFunc<T,T,T>): TSequence<T>; overload; inline;

    /// <summary>Returns the elements that pass the test, preserving their original order.</summary>
    /// <param name="aPredicate">The selection predicate.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Select(const aPredicate: TConstPredicate<T>): TSequence<T>; inline;

    /// <summary>Determines whether two sequences contain equal elements in the same order.</summary>
    /// <param name="aSource">The sequence to compare against.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    function SequenceEqual(const aSource: TSequence<T>; const aComparer: IEqualityComparer<T> = nil): boolean; inline;

    /// <summary>
    ///   Transforms the entire collection and uses the complete array returned by the function without copying it.
    /// </summary>
    /// <param name="aFunc">Receives the source view and returns a view of an entire array.</param>
    /// <exception cref="EEnsureError">The function is nil or its result does not cover an entire array.</exception>
    function SequenceTransform<R>(const aFunc: TConstFunc<TIndex<T>, TIndex<R>>): TSequence<R>; inline;

    /// <summary>Returns the only element, or None if the collection does not contain exactly one element.</summary>
    function Single: TOption<T>; overload; inline;

    /// <summary>Returns the only matching element, or None if zero or multiple elements match.</summary>
    /// <param name="aPredicate">The predicate used to identify a matching element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Single(const aPredicate: TConstPredicate<T>): TOption<T>; overload; inline;

    /// <summary>Skips the specified number of leading elements.</summary>
    /// <param name="aCount">The non-negative number of elements to skip.</param>
    /// <exception cref="EEnsureError">The count is negative.</exception>
    function Skip(const aCount: integer): TSequence<T>; inline;

    /// <summary>Skips leading elements while the predicate is satisfied.</summary>
    /// <param name="aPredicate">The predicate to evaluate.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function SkipWhile(const aPredicate: TConstPredicate<T>): TSequence<T>; inline;

    /// <summary>Returns a sorted copy of the elements using the requested ordering.</summary>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    function Sort(const aComparer: IComparer<T> = nil): TSequence<T>; inline;

    /// <summary>Returns a copy sorted by the key selected for each element.</summary>
    /// <param name="aKeySelector">Selects the key for each element.</param>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function SortBy<K>(
      const aKeySelector: TConstFunc<T,K>;
      const aComparer: IComparer<K> = nil): TSequence<T>; inline;

    /// <summary>Determines whether this sequence begins with a specified pattern.</summary>
    /// <param name="aPattern">The prefix to match.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    function StartsWith(const aPattern: TSequence<T>; const aComparer: IEqualityComparer<T> = nil): boolean; inline;

    /// <summary>Copies the requested range into an independent collection.</summary>
    /// <param name="aStartIndex">The zero-based start position. Negative positions count back from the end.</param>
    /// <param name="aLength">The maximum number of elements to include. A nonpositive length selects none.</param>
    function Sub(const aStartIndex: integer = 0; const aLength: integer = MaxInt): TSequence<T>; overload; inline;

    /// <summary>Copies the elements at the requested positions in the order given.</summary>
    /// <param name="aIndices">
    ///   Zero-based positions to copy, in the order requested. Repeated positions are allowed.
    /// </param>
    /// <exception cref="EEnsureError">An index is outside the source.</exception>
    function Sub(const aIndices: array of integer): TSequence<T>; overload;

    /// <summary>Excludes all elements present in the right-hand sequence.</summary>
    class operator Subtract(const aLeft, aRight: TSequence<T>): TSequence<T>;

    /// <summary>Excludes all elements present in the right-hand sequence.</summary>
    class operator Subtract(const aLeft: TSequence<T>; const aRight: array of T): TSequence<T>;

    /// <summary>Takes up to the specified number of leading elements.</summary>
    /// <param name="aCount">The non-negative number of elements to take.</param>
    /// <exception cref="EEnsureError">The count is negative.</exception>
    function Take(const aCount: integer): TSequence<T>; inline;

    /// <summary>Takes leading elements while the predicate is satisfied.</summary>
    /// <param name="aPredicate">The predicate to evaluate.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function TakeWhile(const aPredicate: TConstPredicate<T>): TSequence<T>; inline;

    /// <summary>Applies a function to the whole collection and copies the resulting elements.</summary>
    /// <param name="aFunc">Receives the source view and returns the elements to copy.</param>
    /// <exception cref="EEnsureError">The transformation function is not assigned.</exception>
    function Transform<R>(const aFunc: TConstFunc<TIndex<T>, TIndex<R>>): TSequence<R>; inline;

    /// <summary>Produces the distinct elements contained in either sequence.</summary>
    /// <param name="aSource">The sequence to combine with.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    function Union(const aSource: TSequence<T>; const aComparer: IEqualityComparer<T> = nil): TSequence<T>; inline;

    /// <summary>Combines corresponding elements in order, stopping when the shorter input ends.</summary>
    /// <param name="aSecond">The second input collection.</param>
    /// <param name="aFunc">Combines elements at the same position in each source.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Zip<U,R>(const aSecond: TIndex<U>; const aFunc: TConstFunc<T,U,R>): TSequence<R>; inline;
  end;

  /// <summary>Provides ordered enumeration of a sequence.</summary>
  TSequenceEnumerable<T> = class(TEnumerable<T>)
  strict private
    fSequence: TSequence<T>;
  protected
    function DoGetEnumerator: TEnumerator<T>; override;
  public
    /// <summary>Creates an enumerable over the supplied elements without copying them.</summary>
    /// <param name="aSequence">The sequence to enumerate.</param>
    constructor Create(const aSequence: TSequence<T>);
  end;

  {$endregion}

  {$region 'TSlice'}

  /// <summary>Provides a writable view of a range of elements. Changes affect the original collection.</summary>
  /// <remarks>
  ///   When the view refers to a list, keep the list alive and avoid changing its size while using the view.
  /// </remarks>
  TSlice<T> = record
  private
    fList:       TList<T>;
    fArray:      TArray<T>;
    fSource:     TViewSource;
    fSourceLow:  integer;
    fSourceHigh: integer;
    fCount:      integer;

    function GetIsEmpty: boolean; inline;

    function GetHasItems: boolean; inline;

    function GetItem(const aIndex: integer): T; inline;

    function GetFirst: T; inline;

    function GetLast: T; inline;

    function GetHigh: integer; inline;

    function GetLow: integer; inline;

    procedure SetItem(const aIndex: integer; const aItem: T); inline;

    procedure Clear; inline;
  public
    /// <summary>Reads or replaces the element at a zero-based position in the slice.</summary>
    /// <param name="aIndex">The zero-based position to read or update.</param>
    /// <exception cref="EEnsureError">The index is outside the collection.</exception>
    property Item[const aIndex: integer]: T read GetItem write SetItem; default;

    /// <summary>Returns the number of elements in the slice.</summary>
    property Count: integer read fCount;

    /// <summary>Returns True when the collection contains no elements.</summary>
    property IsEmpty: boolean read GetIsEmpty;

    /// <summary>Returns True when the collection contains at least one element.</summary>
    property HasItems: boolean read GetHasItems;

    /// <summary>Returns zero, the starting index used by this collection.</summary>
    property Low: integer read GetLow;

    /// <summary>Returns the last valid index, or -1 when the collection is empty.</summary>
    property High: integer read GetHigh;

    /// <summary>Returns the first element of a nonempty collection.</summary>
    /// <exception cref="EEnsureError">The collection is empty.</exception>
    property FirstItem: T read GetFirst;

    /// <summary>Returns the last element of a nonempty collection.</summary>
    /// <exception cref="EEnsureError">The collection is empty.</exception>
    property LastItem: T read GetLast;

    /// <summary>Creates an enumerator over the elements of the slice.</summary>
    function GetEnumerator: TViewEnumerator<T>;

    /// <summary>Returns the element at the requested index, or None if the index is out of range.</summary>
    /// <param name="aIndex">The zero-based position to read.</param>
    function ItemAt(const aIndex: Integer): TOption<T>;

    /// <summary>Creates a writable view of a contiguous region of an array.</summary>
    /// <param name="aSource">The source array.</param>
    /// <param name="aLow">The zero-based index of the first element to include.</param>
    /// <param name="aHigh">The zero-based index of the last element to include.</param>
    /// <exception cref="EEnsureError">
    ///   Either index is outside the source or the upper index precedes the lower index.
    /// </exception>
    class function From(const aSource: TArray<T>; const aLow, aHigh: integer): TSlice<T>; overload; static;

    /// <summary>Creates a writable view of a contiguous region of a list.</summary>
    /// <param name="aSource">The source list.</param>
    /// <param name="aLow">The zero-based index of the first element to include.</param>
    /// <param name="aHigh">The zero-based index of the last element to include.</param>
    /// <exception cref="EEnsureError">The list is nil or the inclusive range is invalid.</exception>
    class function From(const aSource: TList<T>; const aLow, aHigh: integer): TSlice<T>; overload; static;

    /// <summary>Creates a writable view of the array without copying its elements.</summary>
    /// <param name="aSource">The source to convert.</param>
    class operator Implicit(const aSource: TArray<T>): TSlice<T>; overload;

    /// <summary>Creates a writable view of the list without copying its elements.</summary>
    /// <param name="aSource">The list to view.</param>
    class operator Implicit(const aSource: TList<T>): TSlice<T>; overload;

    /// <summary>Copies the open array into a new writable slice.</summary>
    /// <param name="aSource">The source to convert.</param>
    class operator Implicit(const aSource: array of T): TSlice<T>; overload;

    /// <summary>Copies the elements of a slice into a sequence.</summary>
    /// <param name="aSource">The source to convert.</param>
    class operator Implicit(const aSource: TSlice<T>): TSequence<T>; overload;

    /// <summary>Creates a writable view of the sequence elements.</summary>
    /// <param name="aSource">The source to convert.</param>
    class operator Implicit(const aSource: TSequence<T>): TSlice<T>; overload;

    /// <summary>Creates a read-only index representing the elements of a slice.</summary>
    /// <param name="aSource">The source to convert.</param>
    class operator Implicit(const aSource: TSlice<T>): TIndex<T>; overload;

    /// <summary>Copies the elements into a new array in their current order.</summary>
    function ToArray: TArray<T>;

    /// <summary>Copies the elements into a new list in their current order.</summary>
    /// <remarks>The caller must free the returned list.</remarks>
    function ToList: TList<T>;

    /// <summary>Returns a read-only indexed view of the same elements without copying them.</summary>
    function ToIndex: TIndex<T>; inline;

    /// <summary>Returns an enumerable that visits the elements in their current order.</summary>
    /// <remarks>The caller must free the returned enumerable. Keep any source list alive during enumeration.</remarks>
    function ToEnumerable: TEnumerable<T>;

    /// <summary>Determines whether all elements satisfy the predicate.</summary>
    /// <param name="aPredicate">The predicate to evaluate.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function All(const aPredicate: TConstPredicate<T>): boolean; inline;

    /// <summary>Determines whether any element satisfies the predicate.</summary>
    /// <param name="aPredicate">The predicate to evaluate.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Any(const aPredicate: TConstPredicate<T>): boolean; inline;

    /// <summary>Searches sorted elements and returns the first matching index, or -1 if absent.</summary>
    /// <param name="aItem">The item to search for.</param>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    /// <remarks>The source must already be sorted using the same ordering.</remarks>
    function BinarySearch(const aItem: T; const aComparer: IComparer<T> = nil): integer; inline;

    /// <summary>Applies the function to each element and keeps only results that contain a value.</summary>
    /// <param name="aFunc">Returns a value to keep or None to skip the element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Choose<R>(const aFunc: TConstFunc<T, TOption<R>>): TSequence<R>; inline;

    /// <summary>
    ///   Pairs each element with every element of the other collection and keeps only results that contain a
    ///   value.
    /// </summary>
    /// <param name="aOther">The other collection to process.</param>
    /// <param name="aPredicateMapper">Returns a value for each pair to include, or None to omit the pair.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Combine<U,R>(const aOther: TIndex<U>; const aPredicateMapper: TConstFunc<T,U,TOption<R>>): TSequence<R>; inline;

    /// <summary>Appends the second collection to the first, preserving order and duplicates.</summary>
    /// <param name="aSource">The elements to process.</param>
    function Concat(const aSource: TIndex<T>): TSequence<T>; inline;

    /// <summary>Returns True if any element equals the requested value.</summary>
    /// <param name="aItem">The element to locate.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    function Contains(const aItem: T; const aComparer: IEqualityComparer<T> = nil): boolean; inline;

    /// <summary>Overwrites this slice with the elements of an equally sized source.</summary>
    /// <param name="aSource">The source collection.</param>
    /// <exception cref="EEnsureError">The source and destination have different lengths.</exception>
    function CopyFrom(const aSource: TIndex<T>): TSlice<T>; inline;

    /// <summary>Counts the occurrences of a specified value in this collection.</summary>
    /// <param name="aItem">The value to count.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    function CountOf(const aItem: T; const aComparer: IEqualityComparer<T> = nil): integer; inline;

    /// <summary>Counts the elements of this collection that satisfy a predicate.</summary>
    /// <param name="aPredicate">The predicate used to test each element.</param>
    /// <exception cref="EEnsureError">The predicate is nil.</exception>
    function CountWhere(const aPredicate: TConstPredicate<T>): integer; inline;

    /// <summary>Returns distinct elements absent from the other source.</summary>
    /// <param name="aSource">The elements to process.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    function Difference(const aSource: TIndex<T>;
      const aComparer: IEqualityComparer<T> = nil): TSequence<T>; inline;

    /// <summary>Keeps the first occurrence of each distinct value in source order.</summary>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    function Distinct(const aComparer: IEqualityComparer<T> = nil): TSequence<T>; inline;

    /// <summary>Keeps the first element for each distinct key in source order.</summary>
    /// <param name="aKeySelector">Selects the key for each element.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function DistinctBy<K>(
      const aKeySelector: TConstFunc<T,K>;
      const aComparer: IEqualityComparer<K> = nil): TSequence<T>; inline;

    /// <summary>Determines whether this slice ends with a specified pattern.</summary>
    /// <param name="aPattern">The suffix to match.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    function EndsWith(const aPattern: TIndex<T>; const aComparer: IEqualityComparer<T> = nil): boolean; inline;

    /// <summary>Evaluates the source using a custom function.</summary>
    /// <param name="aFunc">Computes a result from the entire collection.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Evaluate<R>(const aFunc: TConstFunc<TIndex<T>,R>): R; inline;

    /// <summary>Assigns the specified value to every element within the slice.</summary>
    /// <param name="aValue">The value to assign to each element.</param>
    function Fill(const aValue: T):TSlice<T>; inline;

    /// <summary>Fills the slice with values produced by an indexed generator.</summary>
    /// <param name="aGenerator">The indexed value generator.</param>
    /// <exception cref="EEnsureError">The generator is nil.</exception>
    function FillWith(const aGenerator: TConstFunc<integer, T>): TSlice<T>; inline;

    /// <summary>Returns the first matching element, or None if no element passes the test.</summary>
    /// <param name="aPredicate">The predicate used to identify a matching element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Find(const aPredicate: TConstPredicate<T>): TOption<T>; inline;

    /// <summary>Returns the index of the first matching element, or -1 if none match.</summary>
    /// <param name="aPredicate">The search predicate.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function FindIndex(const aPredicate: TConstPredicate<T>): integer; inline;

    /// <summary>Returns the first element, or None if the collection is empty.</summary>
    function First: TOption<T>; inline;

    /// <summary>Transforms each element into a collection and joins the results in source order.</summary>
    /// <param name="aFunc">Returns the elements to include for each input.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function FlatMap<R>(const aFunc: TConstFunc<T, TArray<R>>): TSequence<R>; inline;

    /// <summary>Performs the specified action on each element in source order.</summary>
    /// <param name="aAction">The action to perform.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    procedure ForEach(const aAction: TConstProc<T>); inline;

    /// <summary>Computes a result at each position using the index and the complete source view.</summary>
    /// <param name="aFunc">Computes a value from the current position and the indexed source.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function IndexMap<R>(const aFunc: TConstFunc<TIndex<T>, integer, R>): TSequence<R>; inline;

    /// <summary>Returns the first index of the requested value, or -1 if absent.</summary>
    /// <param name="aItem">The element to locate.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    function IndexOf(const aItem: T; const aComparer: IEqualityComparer<T> = nil): integer; inline;

    /// <summary>Returns elements common to both sources.</summary>
    /// <param name="aSource">The elements to process.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    function Intersect(const aSource: TIndex<T>; const aComparer: IEqualityComparer<T> = nil): TSequence<T>; inline;

    /// <summary>Determines whether the elements are ordered according to the specified comparer.</summary>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    function IsSorted(const aComparer: IComparer<T> = nil): boolean; inline;

    /// <summary>Returns the last element, or None if the collection is empty.</summary>
    function Last: TOption<T>; inline;

    /// <summary>Applies a function to each element and returns the results in source order.</summary>
    /// <param name="aFunc">Computes the result for each element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Map<R>(const aFunc: TConstFunc<T,R>): TSequence<R>; inline;

    /// <summary>Merges two sorted sources.</summary>
    /// <param name="aSource">The elements to process.</param>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    /// <remarks>Both inputs must already be sorted using the same ordering.</remarks>
    function Merge(const aSource: TIndex<T>; const aComparer: IComparer<T> = nil): TSequence<T>; inline;

    /// <summary>Moves an element to another position within this slice in place.</summary>
    /// <param name="aFromIndex">The relative index of the element to move.</param>
    /// <param name="aToIndex">The relative destination index.</param>
    /// <exception cref="EEnsureError">Either index is outside the bounds of the slice.</exception>
    function Move(const aFromIndex, aToIndex: integer): TSlice<T>; inline;

    /// <summary>Determines whether no element satisfies the predicate.</summary>
    /// <param name="aPredicate">The predicate to evaluate.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function None(const aPredicate: TConstPredicate<T>): boolean; inline;

    /// <summary>
    ///   Rearranges the slice into the next lexicographic order, returning False without changes if already last.
    /// </summary>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    function NextPermutation(const aComparer: IComparer<T> = nil): boolean; inline;

    /// <summary>Applies a function to each adjacent pair, starting with the first two elements.</summary>
    /// <param name="aFunc">Combines each element with its successor.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Pairwise<R>(const aFunc: TConstFunc<T,T,R>): TSequence<R>; inline;

    /// <summary>Moves matching elements to the front of the slice and returns their count.</summary>
    /// <param name="aPredicate">The partitioning predicate.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Partition(const aPredicate: TConstPredicate<T>): integer; inline;

    /// <summary>
    ///   Rearranges the slice into the previous lexicographic order, returning False without changes if already
    ///   first.
    /// </summary>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    function PrevPermutation(const aComparer: IComparer<T> = nil): boolean; inline;

    /// <summary>Returns the elements that fail the test, preserving their original order.</summary>
    /// <param name="aPredicate">Tests each element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Reject(const aPredicate: TConstPredicate<T>): TSequence<T>; inline;

    /// <summary>Replaces every occurrence of the specified value in this slice.</summary>
    /// <param name="aOldValue">The value to replace.</param>
    /// <param name="aNewValue">The replacement value.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    function Replace(
      const aOldValue, aNewValue: T;
      const aComparer: IEqualityComparer<T> = nil): TSlice<T>; overload; inline;

    /// <summary>Replaces each element of the slice in place with the function result.</summary>
    /// <param name="aFunc">The element projection.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Replace(const aFunc: TConstFunc<T,T>): TSlice<T>; overload; inline;

    /// <summary>Replaces the elements of this slice that pass the test.</summary>
    /// <param name="aPredicate">The element predicate.</param>
    /// <param name="aValue">The replacement value.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function ReplaceIf(const aPredicate: TConstPredicate<T>; const aValue: T): TSlice<T>; inline;

    /// <summary>Reverses the order of the elements in this slice in place.</summary>
    function Reverse: TSlice<T>; inline;

    /// <summary>Rotates the slice in place, left for a positive offset or right for a negative offset.</summary>
    /// <param name="aOffset">
    ///   The rotation offset. Positive values rotate left and negative values rotate right.
    /// </param>
    function Rotate(const aOffset: integer): TSlice<T>; inline;

    /// <summary>Returns the seed followed by each successive accumulated value.</summary>
    /// <param name="aSeed">The initial accumulator value.</param>
    /// <param name="aFunc">Combines the current accumulator with the next element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Scan<R>(const aSeed: R; const aFunc: TConstFunc<R,T,R>): TSequence<R>; overload; inline;

    /// <summary>Returns each successive accumulated value, starting with the first element.</summary>
    /// <param name="aFunc">Combines the current accumulator with the next element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Scan(const aFunc: TConstFunc<T,T,T>): TSequence<T>; overload; inline;

    /// <summary>Returns the elements that pass the test, preserving their original order.</summary>
    /// <param name="aPredicate">Tests each element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Select(const aPredicate: TConstPredicate<T>): TSequence<T>; inline;

    /// <summary>
    ///   Determines whether the slice and the specified sequence contain equal elements in the same order.
    /// </summary>
    /// <param name="aSource">The collection to compare against.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    function SequenceEqual(const aSource: TIndex<T>; const aComparer: IEqualityComparer<T> = nil): boolean; inline;

    /// <summary>
    ///   Transforms the entire collection and uses the complete array returned by the function without copying it.
    /// </summary>
    /// <param name="aFunc">Receives the source view and returns a view of an entire array.</param>
    /// <exception cref="EEnsureError">The function is nil or its result does not cover an entire array.</exception>
    function SequenceTransform<R>(const aFunc: TConstFunc<TIndex<T>,TIndex<R>>): TSequence<R>; inline;

    /// <summary>Shifts the elements of this slice to the left in place.</summary>
    /// <param name="aOffset">The number of positions to shift.</param>
    /// <param name="aValue">The value assigned to vacated positions.</param>
    /// <exception cref="EEnsureError">The offset is negative.</exception>
    function ShiftLeft(const aOffset: integer; const aValue: T): TSlice<T>; inline;

    /// <summary>Shifts the elements of this slice to the right in place.</summary>
    /// <param name="aOffset">The number of positions to shift.</param>
    /// <param name="aValue">The value assigned to vacated positions.</param>
    /// <exception cref="EEnsureError">The offset is negative.</exception>
    function ShiftRight(const aOffset: integer; const aValue: T): TSlice<T>; inline;

    /// <summary>Randomly rearranges the elements within the slice in place.</summary>
    function Shuffle: TSlice<T>; inline;

    /// <summary>Returns the only element, or None if the collection does not contain exactly one element.</summary>
    function Single: TOption<T>; overload; inline;

    /// <summary>Returns the only matching element, or None if zero or multiple elements match.</summary>
    /// <param name="aPredicate">The predicate used to identify a matching element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Single(const aPredicate: TConstPredicate<T>): TOption<T>; overload; inline;

    /// <summary>Returns elements after skipping the specified count.</summary>
    /// <param name="aCount">The number of elements to include.</param>
    /// <exception cref="EEnsureError">The count is negative.</exception>
    function Skip(const aCount: integer): TSequence<T>; inline;

    /// <summary>Skips leading elements satisfying the predicate.</summary>
    /// <param name="aPredicate">Tests each element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function SkipWhile(const aPredicate: TConstPredicate<T>): TSequence<T>; inline;

    /// <summary>Sorts the elements of this slice in place.</summary>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    function Sort(const aComparer: IComparer<T> = nil): TSlice<T>; inline;

    /// <summary>Sorts this slice in place by the key selected for each element.</summary>
    /// <param name="aKeySelector">Selects the key for each element.</param>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    /// <exception cref="EEnsureError">The key selector is nil.</exception>
    function SortBy<K>(const aKeySelector: TConstFunc<T, K>; const aComparer: IComparer<K> = nil): TSlice<T>; inline;

    /// <summary>Determines whether this slice begins with a specified pattern.</summary>
    /// <param name="aPattern">The prefix to match.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    function StartsWith(const aPattern: TIndex<T>; const aComparer: IEqualityComparer<T> = nil): boolean; inline;

    /// <summary>Copies the requested range into an independent collection.</summary>
    /// <param name="aStartIndex">The zero-based start position. Negative positions count back from the end.</param>
    /// <param name="aLength">The maximum number of elements to include. A nonpositive length selects none.</param>
    function Sub(const aStartIndex: integer = 0; const aLength: integer = MaxInt): TSequence<T>; overload; inline;

    /// <summary>Copies the elements at the requested positions in the order given.</summary>
    /// <param name="aIndices">
    ///   Zero-based positions to copy, in the order requested. Repeated positions are allowed.
    /// </param>
    /// <exception cref="EEnsureError">An index is outside the source.</exception>
    function Sub(const aIndices: array of integer): TSequence<T>; overload;

    /// <summary>Returns a writable view of the requested region, sharing the original elements.</summary>
    /// <param name="aStartIndex">The zero-based start position. Negative positions count back from the end.</param>
    /// <param name="aLength">The maximum number of elements to include. A nonpositive length selects none.</param>
    function SubSlice(const aStartIndex: integer = 0; const aLength: integer = MaxInt): TSlice<T>; inline;

    /// <summary>Exchanges two elements within the slice.</summary>
    /// <param name="aFirst">The first relative index.</param>
    /// <param name="aSecond">The second relative index.</param>
    /// <exception cref="EEnsureError">Either index is outside the slice bounds.</exception>
    function Swap(const aFirst, aSecond: integer): TSlice<T>; inline;

    /// <summary>Exchanges two equally sized regions within this slice in place.</summary>
    /// <param name="aFirstIndex">The relative start of the first region.</param>
    /// <param name="aSecondIndex">The relative start of the second region.</param>
    /// <param name="aLength">The number of elements in each region.</param>
    /// <exception cref="EEnsureError">
    ///   The length is negative, either region is outside the bounds of the slice, or distinct regions overlap.
    /// </exception>
    function SwapRanges(const aFirstIndex, aSecondIndex, aLength: integer): TSlice<T>; inline;

    /// <summary>Returns the first specified number of elements.</summary>
    /// <param name="aCount">The number of elements to include.</param>
    /// <exception cref="EEnsureError">The count is negative.</exception>
    function Take(const aCount: integer): TSequence<T>; inline;

    /// <summary>Returns leading elements satisfying the predicate.</summary>
    /// <param name="aPredicate">Tests each element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function TakeWhile(const aPredicate: TConstPredicate<T>): TSequence<T>; inline;

    /// <summary>Applies a function to the whole collection and copies the resulting elements.</summary>
    /// <param name="aFunc">Receives the source view and returns the elements to copy.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Transform<R>(const aFunc: TConstFunc<TIndex<T>,TIndex<R>>): TSequence<R>; inline;

    /// <summary>Returns the set union of both sources.</summary>
    /// <param name="aSource">The elements to process.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    function Union(const aSource: TIndex<T>; const aComparer: IEqualityComparer<T> = nil): TSequence<T>; inline;

    /// <summary>Combines corresponding elements in order, stopping when the shorter input ends.</summary>
    /// <param name="aSecond">The second input collection.</param>
    /// <param name="aFunc">Combines elements at the same position in each source.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Zip<U,R>(const aSecond: TIndex<U>; const aFunc: TConstFunc<T,U,R>): TSequence<R>; inline;
  end;

  /// <summary>Provides ordered enumeration of a slice.</summary>
  TSliceEnumerable<T> = class(TEnumerable<T>)
  strict private
    fSlice: TSlice<T>;
  protected
    function DoGetEnumerator: TEnumerator<T>; override;
  public
    /// <summary>Creates an enumerable over the supplied elements without copying them.</summary>
    /// <param name="aSlice">The slice to enumerate.</param>
    constructor Create(const aSlice: TSlice<T>);
  end;

  {$endregion}

  {$region 'TSpan'}

  /// <summary>Provides a read-only view of a range of elements that reflects changes to the source.</summary>
  /// <remarks>
  ///   When the view refers to a list, keep the list alive and avoid changing its size while using the view.
  /// </remarks>
  TSpan<T> = record
  private
    fList:       TList<T>;
    fArray:      TArray<T>;
    fSource:     TViewSource;
    fSourceLow:  integer;
    fSourceHigh: integer;
    fCount:      integer;

    function GetIsEmpty: boolean; inline;

    function GetHasItems: boolean; inline;

    function GetItem(const aIndex: integer): T; inline;

    function GetFirst: T; inline;

    function GetLast: T; inline;

    function GetHigh: integer; inline;

    function GetLow: integer; inline;

    procedure Clear; inline;
  public
    /// <summary>Returns the element at a zero-based position in the collection.</summary>
    /// <param name="aIndex">The zero-based position to read.</param>
    /// <exception cref="EEnsureError">The index is outside the collection.</exception>
    property Item[const aIndex: integer]: T read GetItem; default;

    /// <summary>Returns the number of elements in the span.</summary>
    property Count: integer read fCount;

    /// <summary>Returns True when the collection contains no elements.</summary>
    property IsEmpty: boolean read GetIsEmpty;

    /// <summary>Returns True when the collection contains at least one element.</summary>
    property HasItems: boolean read GetHasItems;

    /// <summary>Returns zero, the starting index used by this collection.</summary>
    property Low: integer read GetLow;

    /// <summary>Returns the last valid index, or -1 when the collection is empty.</summary>
    property High: integer read GetHigh;

    /// <summary>Returns the first element of a nonempty collection.</summary>
    /// <exception cref="EEnsureError">The collection is empty.</exception>
    property FirstItem: T read GetFirst;

    /// <summary>Returns the last element of a nonempty collection.</summary>
    /// <exception cref="EEnsureError">The collection is empty.</exception>
    property LastItem: T read GetLast;

    /// <summary>Returns the element at the requested index, or None if the index is out of range.</summary>
    /// <param name="aIndex">The zero-based position to read.</param>
    function ItemAt(const aIndex: Integer): TOption<T>;

    /// <summary>Creates an enumerator over the elements of the span.</summary>
    function GetEnumerator: TViewEnumerator<T>;

    /// <summary>Creates a read-only view of a contiguous region of an array.</summary>
    /// <param name="aSource">The source array.</param>
    /// <param name="aLow">The zero-based index of the first element to include.</param>
    /// <param name="aHigh">The zero-based index of the last element to include.</param>
    /// <exception cref="EEnsureError">
    ///   Either index is outside the source or the upper index precedes the lower index.
    /// </exception>
    class function From(const aSource: TArray<T>; const aLow, aHigh: integer): TSpan<T>; overload; static;

    /// <summary>Creates a read-only view of a contiguous region of a list.</summary>
    /// <param name="aSource">The source list.</param>
    /// <param name="aLow">The zero-based index of the first element to include.</param>
    /// <param name="aHigh">The zero-based index of the last element to include.</param>
    /// <exception cref="EEnsureError">The list is nil or the inclusive range is invalid.</exception>
    class function From(const aSource: TList<T>; const aLow, aHigh: integer): TSpan<T>; overload; static;

    /// <summary>Creates a read-only view of the specified inclusive range without copying its elements.</summary>
    /// <param name="aSource">The elements to process.</param>
    /// <param name="aLow">The zero-based index of the first element to include.</param>
    /// <param name="aHigh">The zero-based index of the last element to include.</param>
    /// <exception cref="EEnsureError">
    ///   Either index is outside the source or the upper index precedes the lower index.
    /// </exception>
    class function From(const aSource: TIndex<T>; const aLow, aHigh: integer): TSpan<T>; overload; static;

    /// <summary>Creates a read-only view of the array without copying its elements.</summary>
    /// <param name="aSource">The source to convert.</param>
    class operator Implicit(const aSource: TArray<T>): TSpan<T>; overload;

    /// <summary>Creates a read-only view of the list without copying its elements.</summary>
    /// <param name="aSource">The list to view.</param>
    class operator Implicit(const aSource: TList<T>): TSpan<T>; overload;

    /// <summary>Copies the open array into a new read-only span.</summary>
    /// <param name="aSource">The source to convert.</param>
    class operator Implicit(const aSource: array of T): TSpan<T>; overload;

    /// <summary>Copies the elements of a span into a sequence.</summary>
    /// <param name="aSource">The source to convert.</param>
    class operator Implicit(const aSource: TSpan<T>): TSequence<T>; overload;

    /// <summary>Creates a read-only view of the sequence elements.</summary>
    /// <param name="aSource">The source to convert.</param>
    class operator Implicit(const aSource: TSequence<T>): TSpan<T>; overload;

    /// <summary>Creates a read-only view of the region represented by a slice.</summary>
    /// <param name="aSource">The source to convert.</param>
    class operator Implicit(const aSource: TSlice<T>): TSpan<T>; overload;

    /// <summary>Views the same range of elements as a read-only span.</summary>
    /// <param name="aSource">The source to convert.</param>
    class operator Implicit(const aSource: TIndex<T>): TSpan<T>; overload;

    /// <summary>Views the same range of elements through a read-only index.</summary>
    /// <param name="aSource">The source to convert.</param>
    class operator Implicit(const aSource: TSpan<T>): TIndex<T>; overload;

    /// <summary>Returns a read-only indexed view of the same elements without copying them.</summary>
    function ToIndex: TIndex<T>; inline;

    /// <summary>Copies the elements into a new array in their current order.</summary>
    function ToArray: TArray<T>;

    /// <summary>Copies the elements into a new list in their current order.</summary>
    /// <remarks>The caller must free the returned list.</remarks>
    function ToList: TList<T>;

    /// <summary>Returns an enumerable that visits the elements in their current order.</summary>
    /// <remarks>The caller must free the returned enumerable. Keep any source list alive during enumeration.</remarks>
    function ToEnumerable: TEnumerable<T>;

    /// <summary>Determines whether any element satisfies the predicate.</summary>
    /// <param name="aPredicate">The predicate to evaluate.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Any(const aPredicate: TConstPredicate<T>): boolean; inline;

    /// <summary>Determines whether all elements satisfy the predicate.</summary>
    /// <param name="aPredicate">The predicate to evaluate.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function All(const aPredicate: TConstPredicate<T>): boolean; inline;

    /// <summary>Searches sorted elements and returns the first matching index, or -1 if absent.</summary>
    /// <param name="aItem">The item to search for.</param>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    /// <remarks>The source must already be sorted using the same ordering.</remarks>
    function BinarySearch(const aItem: T; const aComparer: IComparer<T> = nil): integer; inline;

    /// <summary>Applies the function to each element and keeps only results that contain a value.</summary>
    /// <param name="aFunc">Returns a value to keep or None to skip the element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Choose<R>(const aFunc: TConstFunc<T, TOption<R>>): TSequence<R>; inline;

    /// <summary>
    ///   Pairs each element with every element of the other collection and keeps only results that contain a
    ///   value.
    /// </summary>
    /// <param name="aOther">The other collection to process.</param>
    /// <param name="aPredicateMapper">Returns a value for each pair to include, or None to omit the pair.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Combine<U,R>(
      const aOther: TIndex<U>;
      const aPredicateMapper: TConstFunc<T,U,TOption<R>>): TSequence<R>; inline;

    /// <summary>Appends the second collection to the first, preserving order and duplicates.</summary>
    /// <param name="aSource">The collection to append.</param>
    function Concat(const aSource: TIndex<T>): TSequence<T>; inline;

    /// <summary>Returns True if any element equals the requested value.</summary>
    /// <param name="aItem">The element to locate.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    function Contains(const aItem: T; const aComparer: IEqualityComparer<T> = nil): boolean; inline;

    /// <summary>Counts the occurrences of a specified value in this collection.</summary>
    /// <param name="aItem">The value to count.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    function CountOf(const aItem: T; const aComparer: IEqualityComparer<T> = nil): integer; inline;

    /// <summary>Counts the elements of this collection that satisfy a predicate.</summary>
    /// <param name="aPredicate">The predicate used to test each element.</param>
    /// <exception cref="EEnsureError">The predicate is nil.</exception>
    function CountWhere(const aPredicate: TConstPredicate<T>): integer; inline;

    /// <summary>Produces the distinct elements not contained in the specified span.</summary>
    /// <param name="aSource">The collection whose elements are excluded.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    function Difference(const aSource: TIndex<T>; const aComparer: IEqualityComparer<T> = nil): TSequence<T>; inline;

    /// <summary>Keeps the first occurrence of each distinct value in source order.</summary>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    function Distinct(const aComparer: IEqualityComparer<T> = nil): TSequence<T>; inline;

    /// <summary>Keeps the first element for each distinct key in source order.</summary>
    /// <param name="aKeySelector">Selects the key for each element.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function DistinctBy<K>(
      const aKeySelector: TConstFunc<T,K>;
      const aComparer: IEqualityComparer<K> = nil): TSequence<T>; inline;

    /// <summary>Determines whether this span ends with a specified pattern.</summary>
    /// <param name="aPattern">The suffix to match.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    function EndsWith(const aPattern: TIndex<T>; const aComparer: IEqualityComparer<T> = nil): boolean; inline;

    /// <summary>Evaluates the source using a custom function.</summary>
    /// <param name="aFunc">Computes a result from the entire collection.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Evaluate<R>(const aFunc: TConstFunc<TIndex<T>,R>): R; inline;

    /// <summary>Returns the first matching element, or None if no element passes the test.</summary>
    /// <param name="aPredicate">The predicate used to identify a matching element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Find(const aPredicate: TConstPredicate<T>): TOption<T>; inline;

    /// <summary>Returns the index of the first matching element, or -1 if none match.</summary>
    /// <param name="aPredicate">The search predicate.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function FindIndex(const aPredicate: TConstPredicate<T>): integer; inline;

    /// <summary>Returns the first element, or None if the collection is empty.</summary>
    function First: TOption<T>; inline;

    /// <summary>Transforms each element into a collection and joins the results in source order.</summary>
    /// <param name="aFunc">Returns the elements to include for each input.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function FlatMap<R>(const aFunc: TConstFunc<T, TArray<R>>): TSequence<R>; inline;

    /// <summary>Performs the specified action on each element in source order.</summary>
    /// <param name="aAction">The action to perform.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    procedure ForEach(const aAction: TConstProc<T>); inline;

    /// <summary>Computes a result at each position using the index and the complete source view.</summary>
    /// <param name="aFunc">Computes a value from the current position and the indexed source.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function IndexMap<R>(const aFunc: TConstFunc<TIndex<T>, integer, R>): TSequence<R>; inline;

    /// <summary>Returns the first index of the requested value, or -1 if absent.</summary>
    /// <param name="aItem">The element to locate.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    function IndexOf(const aItem: T; const aComparer: IEqualityComparer<T> = nil): integer; inline;

    /// <summary>Produces the distinct elements common to both spans.</summary>
    /// <param name="aSource">The collection to intersect with.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    function Intersect(const aSource: TIndex<T>; const aComparer: IEqualityComparer<T> = nil): TSequence<T>; inline;

    /// <summary>Determines whether the elements are ordered according to the specified comparer.</summary>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    function IsSorted(const aComparer: IComparer<T> = nil): boolean; inline;

    /// <summary>Returns the last element, or None if the collection is empty.</summary>
    function Last: TOption<T>; inline;

    /// <summary>Applies a function to each element and returns the results in source order.</summary>
    /// <param name="aFunc">The projection function.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Map<R>(const aFunc: TConstFunc<T, R>): TSequence<R>; inline;

    /// <summary>
    ///   Merges two ordered sources into a single ordered result, preserving all elements from both sources.
    /// </summary>
    /// <param name="aSource">The second ordered source to merge.</param>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    /// <remarks>Both inputs must already be sorted using the same ordering.</remarks>
    function Merge(const aSource: TIndex<T>; const aComparer: IComparer<T> = nil): TSequence<T>; inline;

    /// <summary>Determines whether no element satisfies the predicate.</summary>
    /// <param name="aPredicate">The predicate to evaluate.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function None(const aPredicate: TConstPredicate<T>): boolean; inline;

    /// <summary>Applies a function to each adjacent pair, starting with the first two elements.</summary>
    /// <param name="aFunc">Combines each element with its successor.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Pairwise<R>(const aFunc: TConstFunc<T,T,R>): TSequence<R>; inline;

    /// <summary>Returns the elements that fail the test, preserving their original order.</summary>
    /// <param name="aPredicate">The rejection predicate.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Reject(const aPredicate: TConstPredicate<T>): TSequence<T>; inline;

    /// <summary>Returns a copy with every occurrence of the specified value replaced.</summary>
    /// <param name="aOldValue">The value to replace.</param>
    /// <param name="aNewValue">The replacement value.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    function Replace(const aOldValue, aNewValue: T; const aComparer: IEqualityComparer<T> = nil): TSequence<T>; inline;

    /// <summary>Returns a copy of the elements in reverse order.</summary>
    function Reverse: TSequence<T>; inline;

    /// <summary>Returns the seed followed by each successive accumulated value.</summary>
    /// <param name="aSeed">The initial accumulator value.</param>
    /// <param name="aFunc">Combines the current accumulator with the next element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Scan<R>(const aSeed: R; const aFunc: TConstFunc<R,T,R>): TSequence<R>; overload; inline;

    /// <summary>Returns each successive accumulated value, starting with the first element.</summary>
    /// <param name="aFunc">Combines the current accumulator with the next element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Scan(const aFunc: TConstFunc<T,T,T>): TSequence<T>; overload; inline;

    /// <summary>Returns the elements that pass the test, preserving their original order.</summary>
    /// <param name="aPredicate">The selection predicate.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Select(const aPredicate: TConstPredicate<T>): TSequence<T>; inline;

    /// <summary>Determines whether two spans contain equal elements in the same order.</summary>
    /// <param name="aSource">The collection to compare against.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    function SequenceEqual(const aSource: TIndex<T>; const aComparer: IEqualityComparer<T> = nil): boolean; inline;

    /// <summary>
    ///   Transforms the entire collection and uses the complete array returned by the function without copying it.
    /// </summary>
    /// <param name="aFunc">Receives the source view and returns a view of an entire array.</param>
    /// <exception cref="EEnsureError">The function is nil or its result does not cover an entire array.</exception>
    function SequenceTransform<R>(const aFunc: TConstFunc<TIndex<T>,TIndex<R>>): TSequence<R>; inline;

    /// <summary>Returns the only element, or None if the collection does not contain exactly one element.</summary>
    function Single: TOption<T>; overload; inline;

    /// <summary>Returns the only matching element, or None if zero or multiple elements match.</summary>
    /// <param name="aPredicate">The predicate used to identify a matching element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Single(const aPredicate: TConstPredicate<T>): TOption<T>; overload; inline;

    /// <summary>Skips the specified number of leading elements.</summary>
    /// <param name="aCount">The non-negative number of elements to skip.</param>
    /// <exception cref="EEnsureError">The count is negative.</exception>
    function Skip(const aCount: integer): TSequence<T>; inline;

    /// <summary>Skips leading elements while the predicate is satisfied.</summary>
    /// <param name="aPredicate">The predicate to evaluate.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function SkipWhile(const aPredicate: TConstPredicate<T>): TSequence<T>; inline;

    /// <summary>Returns a sorted copy of the elements using the requested ordering.</summary>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    function Sort(const aComparer: IComparer<T> = nil): TSequence<T>; inline;

    /// <summary>Returns a copy sorted by the key selected for each element.</summary>
    /// <param name="aKeySelector">Selects the key for each element.</param>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function SortBy<K>(const aKeySelector: TConstFunc<T,K>; const aComparer: IComparer<K> = nil): TSequence<T>; inline;

    /// <summary>Determines whether this span begins with a specified pattern.</summary>
    /// <param name="aPattern">The prefix to match.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    function StartsWith(const aPattern: TIndex<T>; const aComparer: IEqualityComparer<T> = nil): boolean; inline;

    /// <summary>Copies the requested range into an independent collection.</summary>
    /// <param name="aStartIndex">The zero-based start position. Negative positions count back from the end.</param>
    /// <param name="aLength">The maximum number of elements to include. A nonpositive length selects none.</param>
    function Sub(const aStartIndex: integer = 0; const aLength: integer = MaxInt): TSequence<T>; overload; inline;

    /// <summary>Copies the elements at the requested positions in the order given.</summary>
    /// <param name="aIndices">
    ///   Zero-based positions to copy, in the order requested. Repeated positions are allowed.
    /// </param>
    /// <exception cref="EEnsureError">An index is outside the source.</exception>
    function Sub(const aIndices: array of integer): TSequence<T>; overload;

    /// <summary>Returns a read-only view of the requested region, sharing the original elements.</summary>
    /// <param name="aStartIndex">The zero-based start position. Negative positions count back from the end.</param>
    /// <param name="aLength">The maximum number of elements to include. A nonpositive length selects none.</param>
    function SubSpan(const aStartIndex: integer = 0; const aLength: integer = MaxInt): TSpan<T>; inline;

    /// <summary>Takes up to the specified number of leading elements.</summary>
    /// <param name="aCount">The non-negative number of elements to take.</param>
    /// <exception cref="EEnsureError">The count is negative.</exception>
    function Take(const aCount: integer): TSequence<T>; inline;

    /// <summary>Takes leading elements while the predicate is satisfied.</summary>
    /// <param name="aPredicate">The predicate to evaluate.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function TakeWhile(const aPredicate: TConstPredicate<T>): TSequence<T>; inline;

    /// <summary>Applies a function to the whole collection and copies the resulting elements.</summary>
    /// <param name="aFunc">Receives the source view and returns the elements to copy.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Transform<R>(const aFunc: TConstFunc<TIndex<T>,TIndex<R>>): TSequence<R>; inline;

    /// <summary>Produces the distinct elements contained in either span.</summary>
    /// <param name="aSource">The collection to combine with.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    function Union(const aSource: TIndex<T>; const aComparer: IEqualityComparer<T> = nil): TSequence<T>; inline;

    /// <summary>Combines corresponding elements in order, stopping when the shorter input ends.</summary>
    /// <param name="aSecond">The second input collection.</param>
    /// <param name="aFunc">Combines elements at the same position in each source.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Zip<U,R>(const aSecond: TIndex<U>; const aFunc: TConstFunc<T,U,R>): TSequence<R>; inline;
  end;

  /// <summary>Provides ordered enumeration of a span.</summary>
  TSpanEnumerable<T> = class(TEnumerable<T>)
  strict private
    fSpan: TSpan<T>;
  protected
    function DoGetEnumerator: TEnumerator<T>; override;
  public
    /// <summary>Creates an enumerable over the supplied elements without copying them.</summary>
    /// <param name="aSpan">The span to enumerate.</param>
    constructor Create(const aSpan: TSpan<T>);
  end;

  {$endregion}

  {$region 'TSource'}

  /// <summary>
  ///   Lets collection operations read arrays, lists and other collection types through the same indexed view.
  /// </summary>
  /// <remarks>
  ///   When the view refers to a list, keep the list alive and avoid changing its size while using the view.
  /// </remarks>
  TSource<T> = record
  private
    fSource: TViewSource;
    fArray: TArray<T>;
    fList: TList<T>;
    fSourceLow: integer;
    fCount: integer;

    function GetItem(const aIndex: integer): T; inline;

    function GetLow: integer; inline;

    function GetHigh: integer; inline;

    function GetIsEmpty: Boolean; inline;

    function GetHasItems: Boolean; inline;
  public
    /// <summary>Returns the number of elements in the source.</summary>
    property Count: integer read fCount;

    /// <summary>Returns zero, the starting index used by this collection.</summary>
    property Low: integer read GetLow;

    /// <summary>Returns the last valid index, or -1 when the collection is empty.</summary>
    property High: integer read GetHigh;

    /// <summary>Returns the element at a zero-based position in the collection.</summary>
    /// <param name="aIndex">The zero-based position to read.</param>
    /// <exception cref="EEnsureError">The index is outside the collection.</exception>
    property Item[const aIndex: integer]: T read GetItem; default;

    /// <summary>Returns True when the collection contains no elements.</summary>
    property IsEmpty: Boolean read GetIsEmpty;

    /// <summary>Returns True when the collection contains at least one element.</summary>
    property HasItems: Boolean read GetHasItems;

    /// <summary>Returns an enumerator for the elements in the represented region.</summary>
    function GetEnumerator: TViewEnumerator<T>; inline;

    /// <summary>Copies the elements into a new array in their current order.</summary>
    function ToArray: TArray<T>; inline;

    /// <summary>Copies the elements into a new list in their current order.</summary>
    /// <remarks>The caller must free the returned list.</remarks>
    function ToList: TList<T>;  inline;

    /// <summary>Returns a read-only indexed view of the same elements without copying them.</summary>
    function ToIndex: TIndex<T>; inline;

    /// <summary>Copies the source elements into an independent sequence.</summary>
    function ToSequence: TSequence<T>; inline;

    /// <summary>Returns a read-only span over the same elements.</summary>
    function ToSpan: TSpan<T>; inline;

    /// <summary>Implicitly converts a dynamic array into a source representing all its elements.</summary>
    /// <param name="aSource">The source to convert.</param>
    class operator Implicit(const aSource: TArray<T>): TSource<T>;

    /// <summary>Implicitly converts a list into a source representing all its elements.</summary>
    /// <param name="aSource">The list to view.</param>
    class operator Implicit(const aSource: TList<T>): TSource<T>;

    /// <summary>Implicitly converts an open array into a source representing all its elements.</summary>
    /// <param name="aSource">The source to convert.</param>
    class operator Implicit(const aSource: array of T): TSource<T>;

    /// <summary>Adapts an existing indexed region without copying elements.</summary>
    /// <param name="aSource">The source to convert.</param>
    class operator Implicit(const aSource: TIndex<T>): TSource<T>;

    /// <summary>Provides indexed access to the sequence without copying its elements.</summary>
    /// <param name="aSource">The source to convert.</param>
    class operator Implicit(const aSource: TSequence<T>): TSource<T>;

    /// <summary>Provides read-only access to the elements of the slice.</summary>
    /// <param name="aSource">The source to convert.</param>
    class operator Implicit(const aSource: TSlice<T>): TSource<T>;

    /// <summary>Provides indexed access to the same elements as the span.</summary>
    /// <param name="aSource">The source to convert.</param>
    class operator Implicit(const aSource: TSpan<T>): TSource<T>;

    /// <summary>Creates a source representing a contiguous region of an index.</summary>
    /// <param name="aSource">The index to adapt.</param>
    /// <param name="aStartIndex">The offset relative to the supplied index.</param>
    /// <param name="aCount">The number of elements to represent.</param>
    /// <exception cref="EEnsureError">The start position or count is outside the supplied index.</exception>
    class function From(
      const aSource: TIndex<T>;
      const aStartIndex, aCount: integer): TSource<T>; static; inline;
  end;

  {$endregion}

  /// <summary>Holds the elements before a split point in Left and the remaining elements in Right.</summary>
  TSplit<T> = record
    Left: TSequence<T>;
    Right: TSequence<T>;
  end;

  /// <summary>Holds the left and right values from a sequence of pairs in their original order.</summary>
  TUnzip<T,U> = record
  public
    Left: TSequence<T>;
    Right: TSequence<U>;
  end;

  /// <summary>Groups elements into Accepted and Rejected sequences according to a test.</summary>
  TPartition<T> = record
    Accepted: TSequence<T>;
    Rejected: TSequence<T>;
  end;

  /// <summary>An ordered sequence of integers.</summary>
  TIntSequence = TSequence<integer>;

  /// <summary>An ordered sequence of strings.</summary>
  TStrSequence = TSequence<string>;

  /// <summary>An ordered sequence of double-precision numbers.</summary>
  TNumSequence = TSequence<double>;

  /// <summary>A writable view of integers.</summary>
  TIntSlice = TSlice<integer>;

  /// <summary>A writable view of strings.</summary>
  TStrSlice = TSlice<string>;

  /// <summary>A writable view of double-precision numbers.</summary>
  TNumSlice = TSlice<double>;

  /// <summary>A read-only view of integers.</summary>
  TIntSpan = TSpan<integer>;

  /// <summary>A read-only view of strings.</summary>
  TStrSpan = TSpan<string>;

  /// <summary>A read-only view of double-precision numbers.</summary>
  TNumSpan = TSpan<double>;

  {$region 'TDispose'}

  /// <summary>Releases objects in collections or applies a cleanup procedure to each element.</summary>
  /// <remarks>
  ///   Free each object only once. Avoid duplicate references and containers that already own their objects.
  /// </remarks>
  TDispose = class sealed
  public
    /// <summary>Frees each object in the span without removing its reference.</summary>
    /// <param name="aSource">The span containing the elements to release.</param>
    class procedure FreeAll<T: class>(const aSource: TSpan<T>); overload; static;

    /// <summary>Runs the cleanup procedure for every element in the span.</summary>
    /// <param name="aSource">The span containing the elements to release.</param>
    /// <param name="aProc">The cleanup procedure to call for each element.</param>
    /// <exception cref="EEnsureError">The cleanup procedure is nil.</exception>
    class procedure FreeAll<T>(const aSource: TSpan<T>; const aProc: TConstProc<T>); overload; static;

    /// <summary>Frees each object and clears the list.</summary>
    /// <param name="aSource">The list to clear.</param>
    /// <param name="aFreeSource">If True, also frees the container and sets its reference to nil.</param>
    class procedure FreeAll<T: class>(var aSource: TList<T>; const aFreeSource: boolean = true); overload; static;

    /// <summary>Clears the dictionary and frees its key objects.</summary>
    /// <param name="aSource">The dictionary to clear.</param>
    /// <param name="aFreeSource">If True, also frees the container and sets its reference to nil.</param>
    class procedure FreeKeys<K: class; V>(
      var aSource: TDictionary<K, V>;
      const aFreeSource: boolean = true); static;

    /// <summary>Clears the dictionary and frees its value objects.</summary>
    /// <param name="aSource">The dictionary to clear.</param>
    /// <param name="aFreeSource">If True, also frees the container and sets its reference to nil.</param>
    class procedure FreeValues<K; V: class>(
      var aSource: TDictionary<K, V>;
      const aFreeSource: boolean = true); static;

    /// <summary>Clears the dictionary and attempts to free its key and value objects.</summary>
    /// <param name="aSource">The dictionary to clear.</param>
    /// <param name="aFreeSource">If True, also frees the container and sets its reference to nil.</param>
    /// <exception cref="EKeyNotFoundException">
    ///   For a nonempty dictionary, cleanup fails after the entries have been removed.
    /// </exception>
    class procedure FreeAll<K,V: class>(
      var aSource: TDictionary<K, V>;
      const aFreeSource: boolean = true); overload; static;
  end;

  {$endregion}

  {$region 'TCxAdapter'}

  /// <summary>Converts strings, string lists and character views to and from collection types.</summary>
  TCxAdapter = class sealed
  strict private
    constructor Create;
  private
    class var fInstance: TCxAdapter;
  public
    /// <summary>Copies the strings into a sequence in list order.</summary>
    /// <param name="aSource">The string list to read, or nil for an empty sequence.</param>
    function From(const aSource: TStrings): TSequence<string>; overload;

    /// <summary>Pairs each string with its associated object in string-list order.</summary>
    /// <param name="aSource">The string list to read, or nil for an empty sequence.</param>
    /// <exception cref="EInvalidCast">An associated object is incompatible with the requested class.</exception>
    function FromPairs<T:class>(const aSource: TStrings): TSequence<TPair<string, T>>; overload;

    /// <summary>Pairs each string with its associated object in string-list order.</summary>
    /// <param name="aSource">The string list to read, or nil for an empty sequence.</param>
    function FromPairs(const aSource: TStrings): TSequence<TPair<string, TObject>>; overload;

    /// <summary>Creates a detached sequence containing the UTF-16 code units of the supplied string.</summary>
    /// <param name="aSource">The elements to process.</param>
    class function From(const aSource: string): TSequence<char>; overload; static;

    /// <summary>Joins the characters of a span into a string in their original order.</summary>
    /// <param name="aSource">The elements to process.</param>
    class function AsString(const aSource: TSpan<char>): string; overload; static;

    /// <summary>Creates a read-only span over all or part of the slice.</summary>
    /// <param name="aSource">The source slice.</param>
    /// <param name="aStartIndex">The zero-based start position. Negative positions count back from the end.</param>
    /// <param name="aLength">The maximum number of elements to include. A nonpositive length selects none.</param>
    class function ToSpan<T>(
      const aSource: TSlice<T>;
      const aStartIndex: integer = 0;
      const aLength: integer = MaxInt): TSpan<T>; static; inline;

    /// <summary>Initialises the shared collection adapter.</summary>
    class constructor Create;

    /// <summary>Releases the shared collection adapter.</summary>
    class destructor Destroy;
  end;

  {$endregion}

  {$region 'TCollect'}

  /// <summary>
  ///   Chains queries and transformations on an ordered collection. Each transformation runs immediately and
  ///   returns a new collection.
  /// </summary>
  TCollect<T> = record
  private
    fItems: TSequence<T>;

    function GetLow: integer; inline;

    function GetHigh: integer; inline;

    function GetHasItems: boolean; inline;

    function GetCount: integer; inline;

    function GetItem(const aIndex: integer): T; inline;

    function GetFirst: T; inline;

    function GetLast: T; inline;

    function GetIsEmpty: boolean; inline;
  public
    /// <summary>Returns the element at a zero-based position in the collection.</summary>
    /// <param name="aIndex">The zero-based position to read.</param>
    /// <exception cref="EEnsureError">The index is outside the collection.</exception>
    property Item[const aIndex: integer]: T read GetItem; default;

    /// <summary>Returns the number of elements in the collection.</summary>
    property Count: integer read GetCount;

    /// <summary>Returns the first element of a nonempty collection.</summary>
    /// <exception cref="EEnsureError">The collection is empty.</exception>
    property FirstItem: T read GetFirst;

    /// <summary>Returns the last element of a nonempty collection.</summary>
    /// <exception cref="EEnsureError">The collection is empty.</exception>
    property LastItem: T read GetLast;

    /// <summary>Returns True when the collection contains no elements.</summary>
    property IsEmpty: boolean read GetIsEmpty;

    /// <summary>Returns True when the collection contains at least one element.</summary>
    property HasItems: boolean read GetHasItems;

    /// <summary>Returns zero, the starting index used by this collection.</summary>
    property Low: integer read GetLow;

    /// <summary>Returns the last valid index, or -1 when the collection is empty.</summary>
    property High: integer read GetHigh;

    /// <summary>Returns the element at the requested index, or None if the index is out of range.</summary>
    /// <param name="aIndex">The zero-based position to read.</param>
    function ItemAt(const aIndex: integer): TOption<T>;

    /// <summary>Creates an enumerator, callers acquiring it explicitly must free it.</summary>
    function GetEnumerator: TSequenceEnumerator<T>;

    /// <summary>Copies the elements into a new array in their current order.</summary>
    function ToArray: TArray<T>;

    /// <summary>Copies the elements into a new list in their current order.</summary>
    /// <remarks>The caller must free the returned list.</remarks>
    function ToList: TList<T>;

    /// <summary>Returns an enumerable that visits the elements in their current order.</summary>
    /// <remarks>The caller must free the returned enumerable.</remarks>
    function ToEnumerable: TEnumerable<T>;

    /// <summary>Returns a read-only indexed view of the same elements without copying them.</summary>
    function ToIndex: TIndex<T>; inline;

    /// <summary>Returns the sequence shared by this collection.</summary>
    function ToSequence: TSequence<T>;

    /// <summary>Copies the open array into a new collection.</summary>
    /// <param name="aSource">The source to convert.</param>
    class operator Implicit(const aSource: array of T): TCollect<T>; overload;

    /// <summary>Copies the array elements into a collection.</summary>
    /// <param name="aSource">The source to convert.</param>
    class operator Implicit(const aSource: TArray<T>): TCollect<T>; overload;

    /// <summary>Collects the elements of the enumerable in order.</summary>
    /// <param name="aSource">The source to convert.</param>
    class operator Implicit(const aSource: TEnumerable<T>): TCollect<T>; overload;

    /// <summary>Collects the remaining elements of the enumerator.</summary>
    /// <param name="aSource">The enumerator to consume.</param>
    /// <remarks>The caller retains ownership of the enumerator.</remarks>
    class operator Implicit(const aSource: TEnumerator<T>): TCollect<T>; overload;

    /// <summary>Creates a collection that shares the sequence elements.</summary>
    /// <param name="aSource">The source to convert.</param>
    class operator Implicit(const aSource: TSequence<T>): TCollect<T>; overload;

    /// <summary>Creates a collection from the elements of a read-only span.</summary>
    /// <param name="aSource">The source to convert.</param>
    class operator Implicit(const aSource: TSpan<T>): TCollect<T>; overload;

    /// <summary>Creates a collection from the elements of a writable slice.</summary>
    /// <param name="aSource">The source to convert.</param>
    class operator Implicit(const aSource: TSlice<T>): TCollect<T>; overload;

    /// <summary>Copies the source elements into a collection.</summary>
    /// <param name="aSource">The source to convert.</param>
    class operator Implicit(const aSource: TSource<T>): TCollect<T>; overload;

    /// <summary>Copies the collection into a new array.</summary>
    /// <param name="aSource">The source to convert.</param>
    class operator Implicit(const aSource: TCollect<T>): TArray<T>; overload;

    /// <summary>Returns a sequence sharing the collection elements.</summary>
    /// <param name="aSource">The source to convert.</param>
    class operator Implicit(const aSource: TCollect<T>): TSequence<T>; overload;

    /// <summary>Returns a read-only view of the collection elements.</summary>
    /// <param name="aSource">The source to convert.</param>
    class operator Implicit(const aSource: TCollect<T>): TSpan<T>; overload;

    /// <summary>Returns a writable view that can change the collection elements.</summary>
    /// <param name="aSource">The source to convert.</param>
    class operator Implicit(const aSource: TCollect<T>): TSlice<T>; overload;

    /// <summary>Returns an indexed source sharing the collection elements.</summary>
    /// <param name="aSource">The source to convert.</param>
    class operator Implicit(const aSource: TCollect<T>): TSource<T>; overload;

    /// <summary>Copies all source elements into a new collection.</summary>
    /// <param name="aSource">The elements to process.</param>
    class function From(const aSource: TSource<T>): TCollect<T>; overload; static;

    /// <summary>Copies the elements at the requested positions in the order given.</summary>
    /// <param name="aSource">The source from which to copy elements.</param>
    /// <param name="aIndices">
    ///   Zero-based positions to copy, in the order requested. Repeated positions are allowed.
    /// </param>
    /// <exception cref="EEnsureError">An index is outside the source.</exception>
    class function From(
      const aSource: TSource<T>;
      const aIndices: array of integer): TCollect<T>; overload; static;

    /// <summary>Copies the requested range into an independent collection.</summary>
    /// <param name="aSource">The source array.</param>
    /// <param name="aStartIndex">The zero-based start position. Negative positions count back from the end.</param>
    /// <param name="aLength">The maximum number of elements to include. A nonpositive length selects none.</param>
    class function From(
      const aSource: TSource<T>;
      const aStartIndex: integer;
      const aLength: integer = MaxInt): TCollect<T>; overload; static; inline;

    /// <summary>Tests whether every element satisfies a predicate.</summary>
    /// <param name="aPredicate">The condition to evaluate for an element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function All(const aPredicate: TConstPredicate<T>): boolean; inline;

    /// <summary>Tests whether at least one element satisfies a predicate.</summary>
    /// <param name="aPredicate">The condition to evaluate for an element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Any(const aPredicate: TConstPredicate<T>): boolean; inline;

    /// <summary>Searches sorted elements and returns the first matching index, or -1 if absent.</summary>
    /// <param name="aItem">The item to search for.</param>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    /// <remarks>The source must already be sorted using the same ordering.</remarks>
    function BinarySearch(const aItem: T; const aComparer: IComparer<T> = nil): integer; inline;

    /// <summary>Searches elements sorted by key and returns the first matching index, or -1 if absent.</summary>
    /// <param name="aKey">The key to locate.</param>
    /// <param name="aKeySelector">Selects the key for each element.</param>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    /// <remarks>The source must already be sorted using the same ordering.</remarks>
    function BinarySearchBy<K>(
      const aKey: K;
      const aKeySelector: TConstFunc<T, K>;
      const aComparer: IComparer<K> = nil): integer; inline;

    /// <summary>Applies the function to each element and keeps only results that contain a value.</summary>
    /// <param name="aFunc">Returns a value to keep or None to skip the element.</param>
    /// <exception cref="EEnsureError">The function is nil.</exception>
    function Choose<R>(const aFunc: TConstFunc<T, TOption<R>>): TCollect<R>; inline;

    /// <summary>Divides the source into consecutive read-only views, with a shorter final view if necessary.</summary>
    /// <param name="aSize">The maximum number of elements per chunk.</param>
    /// <exception cref="EEnsureError">The chunk size is not positive.</exception>
    function Chunk(const aSize: integer): TSequence<TSpan<T>>; inline;

    /// <summary>
    ///   Pairs each element with every element of the other collection and keeps only results that contain a
    ///   value.
    /// </summary>
    /// <param name="aOther">The other collection to process.</param>
    /// <param name="aPredicateMapper">Returns a value for each pair to include, or None to omit the pair.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Combine<U,R>(
      const aOther: TSource<U>;
      const aPredicateMapper: TConstFunc<T,U,TOption<R>>
    ): TCollect<R>; inline;

    /// <summary>Appends the second collection to the first, preserving order and duplicates.</summary>
    /// <param name="aSource">The second source.</param>
    /// <exception cref="EEnsureError">The required size exceeds the supported integer range.</exception>
    function Concat(const aSource: TSource<T>): TCollect<T>; inline;

    /// <summary>Returns True if any element equals the requested value.</summary>
    /// <param name="aItem">The value to search for.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    function Contains(const aItem: T; const aComparer: IEqualityComparer<T> = nil): boolean; inline;

    /// <summary>Counts the occurrences of a specified value in the source.</summary>
    /// <param name="aItem">The value to count.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    function CountOf(const aItem: T; const aComparer: IEqualityComparer<T> = nil): integer; inline;

    /// <summary>Counts the elements of the source that satisfy a predicate.</summary>
    /// <param name="aPredicate">The predicate used to test each element.</param>
    /// <exception cref="EEnsureError">The predicate is nil.</exception>
    function CountWhere(const aPredicate: TConstPredicate<T>): integer; inline;

    /// <summary>Computes the distinct elements of the first source absent from the second.</summary>
    /// <param name="aSource">The second source.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    function Difference(const aSource: TSource<T>; const aComparer: IEqualityComparer<T> = nil): TCollect<T>; inline;

    /// <summary>Keeps the first occurrence of each distinct value in source order.</summary>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    function Distinct(const aComparer: IEqualityComparer<T> = nil): TCollect<T>; inline;

    /// <summary>Keeps the first element for each distinct key in source order.</summary>
    /// <param name="aKeySelector">Selects the key for each element.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function DistinctBy<K>(
      const aKeySelector: TConstFunc<T, K>;
      const aComparer: IEqualityComparer<K> = nil): TCollect<T>; inline;

    /// <summary>Determines whether a sequence ends with a specified pattern.</summary>
    /// <param name="aPattern">The suffix to match.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    function EndsWith(const aPattern: TSpan<T>; const aComparer: IEqualityComparer<T> = nil): boolean; inline;

    /// <summary>Evaluates a function against the entire collection and returns the resulting value.</summary>
    /// <param name="aFunc">Computes a result from the entire collection.</param>
    /// <exception cref="EEnsureError">The evaluation function is not assigned.</exception>
    function Evaluate<R>(const aFunc: TConstFunc<TIndex<T>, R>): R; inline;

    /// <summary>Returns the first matching element, or None if no element passes the test.</summary>
    /// <param name="aPredicate">The condition to evaluate for an element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Find(const aPredicate: TConstPredicate<T>): TOption<T>; inline;

    /// <summary>Returns the index of the first matching element, or -1 if none match.</summary>
    /// <param name="aPredicate">The condition to evaluate.</param>
    /// <exception cref="EEnsureError">The predicate is nil.</exception>
    function FindIndex(const aPredicate: TConstPredicate<T>): integer; inline;

    /// <summary>Returns the last matching element, or None if no element passes the test.</summary>
    /// <param name="aPredicate">The condition to evaluate for an element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function FindLast(const aPredicate: TConstPredicate<T>): TOption<T>; inline;

    /// <summary>Returns the index of the last matching element, or -1 if none match.</summary>
    /// <param name="aPredicate">The condition to evaluate.</param>
    /// <exception cref="EEnsureError">The predicate is nil.</exception>
    function FindLastIndex(const aPredicate: TConstPredicate<T>): integer; inline;

    /// <summary>Returns the first element, or None if the collection is empty.</summary>
    function First: TOption<T>; inline;

    /// <summary>Transforms each element into a collection and joins the results in source order.</summary>
    /// <param name="aFunc">Returns the elements to include for each input.</param>
    /// <exception cref="EEnsureError">
    ///   A required callback is nil. The required size exceeds the supported integer range.
    /// </exception>
    function FlatMap<R>(const aFunc: TConstFunc<T, TArray<R>>): TCollect<R>; inline;

    /// <summary>Invokes an action for each element in forward order.</summary>
    /// <param name="aAction">The action to invoke for each element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    procedure ForEach(const aAction: TConstProc<T>); inline;

    /// <summary>Computes a result at each position using the index and the complete source view.</summary>
    /// <param name="aFunc">Computes a value from the current position and the indexed source.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function IndexMap<R>(const aFunc: TConstFunc<TIndex<T>, integer, R>): TCollect<R>; inline;

    /// <summary>Returns the first index of the requested value, or -1 if absent.</summary>
    /// <param name="aItem">The value to search for.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    function IndexOf(const aItem: T; const aComparer: IEqualityComparer<T> = nil): integer; inline;

    /// <summary>Computes the distinct elements common to both sources.</summary>
    /// <param name="aSource">The second source.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    function Intersect(const aSource: TSource<T>; const aComparer: IEqualityComparer<T> = nil): TCollect<T>; inline;

    /// <summary>
    ///   Creates a sequence by inserting the specified separator between consecutive elements of the source.
    /// </summary>
    /// <param name="aSeparator">The value to insert between elements.</param>
    /// <exception cref="EEnsureError">The result count exceeds MaxInt.</exception>
    function Intersperse(const aSeparator: T): TCollect<T>; overload; inline;

    /// <summary>Determines whether the source elements are ordered according to the specified comparer.</summary>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    function IsSorted(const aComparer: IComparer<T> = nil): boolean; inline;

    /// <summary>Returns the last element, or None if the collection is empty.</summary>
    function Last: TOption<T>; inline;

    /// <summary>Returns the last index of the requested value, or -1 if absent.</summary>
    /// <param name="aItem">The value to locate.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    function LastIndexOf(const aItem: T; const aComparer: IEqualityComparer<T> = nil): integer; inline;

    /// <summary>Applies a function to each element and returns the results in source order.</summary>
    /// <param name="aFunc">Projects each input value to an output value.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Map<R>(const aFunc: TConstFunc<T, R>): TCollect<R>; inline;

    /// <summary>Returns the largest element by key, or None for an empty source.</summary>
    /// <param name="aKeySelector">Selects the key for each element.</param>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    /// <exception cref="EEnsureError">The key selector is nil.</exception>
    function MaxBy<K>(const aKeySelector: TConstFunc<T, K>; const aComparer: IComparer<K> = nil): TOption<T>; inline;

    /// <summary>Returns the largest element, or None for an empty source.</summary>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    function MaxValue(const aComparer: IComparer<T> = nil): TOption<T>; inline;

    /// <summary>
    ///   Merges two ordered sources into a single ordered result, preserving all elements from both sources.
    /// </summary>
    /// <param name="aSource">The second ordered source to merge.</param>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    /// <remarks>Both inputs must already be sorted using the same ordering.</remarks>
    function Merge(const aSource: TSource<T>; const aComparer: IComparer<T> = nil): TCollect<T>; inline;

    /// <summary>Returns the smallest element by key, or None for an empty source.</summary>
    /// <param name="aKeySelector">Selects the key for each element.</param>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    /// <exception cref="EEnsureError">The key selector is nil.</exception>
    function MinBy<K>(const aKeySelector: TConstFunc<T, K>; const aComparer: IComparer<K> = nil): TOption<T>; inline;

    /// <summary>Returns the smallest element, or None for an empty source.</summary>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    function MinValue(const aComparer: IComparer<T> = nil): TOption<T>; inline;

    /// <summary>Tests whether no element satisfies a predicate.</summary>
    /// <param name="aPredicate">The condition to evaluate for an element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function None(const aPredicate: TConstPredicate<T>): boolean; inline;

    /// <summary>Applies a function to each adjacent pair, starting with the first two elements.</summary>
    /// <param name="aFunc">Combines each element with its successor.</param>
    /// <exception cref="EEnsureError">The function is nil.</exception>
    function Pairwise<R>(const aFunc: TConstFunc<T, T, R>): TCollect<R>; inline;

    /// <summary>Combines elements from left to right, returning the seed for an empty source.</summary>
    /// <param name="aSeed">The initial value.</param>
    /// <param name="aFunc">Combines the accumulator and next element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Reduce<R>(const aSeed: R; const aFunc: TConstFunc<R, T, R>): R; overload; inline;

    /// <summary>Combines elements from left to right, returning None for an empty source.</summary>
    /// <param name="aFunc">Combines the accumulator and next element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Reduce(const aFunc: TConstFunc<T, T, T>): TOption<T>; overload; inline;

    /// <summary>Returns the elements that fail the test, preserving their original order.</summary>
    /// <param name="aPredicate">The condition to evaluate for an element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Reject(const aPredicate: TConstPredicate<T>): TCollect<T>; inline;

    /// <summary>Returns a copy with every occurrence of the specified value replaced.</summary>
    /// <param name="aOldValue">The value to replace.</param>
    /// <param name="aNewValue">The replacement value.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    function Replace(
      const aOldValue, aNewValue: T;
      const aComparer: IEqualityComparer<T> = nil): TCollect<T>; inline;

    /// <summary>Returns a copy with each matching element replaced.</summary>
    /// <param name="aPredicate">A predicate identifying the elements to be replaced.</param>
    /// <param name="aValue">The replacement value.</param>
    /// <exception cref="EEnsureError">The predicate is not assigned.</exception>
    function ReplaceIf(
      const aPredicate: TConstPredicate<T>;
      const aValue: T): TCollect<T>; inline;

    /// <summary>Returns a copy of the elements in reverse order.</summary>
    function Reverse: TCollect<T>; inline;

    /// <summary>Returns a copy rotated left for a positive offset or right for a negative offset.</summary>
    /// <param name="aOffset">
    ///   The rotation offset. Positive values rotate towards the beginning of the span, negative values rotate
    ///   towards the end.
    /// </param>
    function Rotate(const aOffset: integer): TCollect<T>; inline;

    /// <summary>Selects random positions without replacement, so no source position is used twice.</summary>
    /// <param name="aCount">
    ///   The requested number of elements, must be nonnegative. Must not exceed the source length.
    /// </param>
    /// <exception cref="EEnsureError">The requested count is negative or exceeds the number of elements.</exception>
    function Sample(const aCount: integer): TCollect<T>; inline;

    /// <summary>Returns the seed followed by each successive accumulated value.</summary>
    /// <param name="aSeed">The initial accumulator value.</param>
    /// <param name="aFunc">Combines the current accumulator with the next element.</param>
    /// <exception cref="EEnsureError">The function is nil or the result count exceeds MaxInt.</exception>
    function Scan<R>(const aSeed: R; const aFunc: TConstFunc<R, T, R>): TCollect<R>; overload; inline;

    /// <summary>Returns each successive accumulated value, starting with the first element.</summary>
    /// <param name="aFunc">Combines the current accumulator with the next element.</param>
    /// <exception cref="EEnsureError">The function is nil.</exception>
    function Scan(const aFunc: TConstFunc<T, T, T>): TCollect<T>; overload; inline;

    /// <summary>Returns the elements that pass the test, preserving their original order.</summary>
    /// <param name="aPredicate">The condition to evaluate for an element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Select(const aPredicate: TConstPredicate<T>): TCollect<T>; inline;

    /// <summary>Determines whether two sequences contain equal elements in the same order.</summary>
    /// <param name="aSource">The second source collection.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    function SequenceEqual(const aSource: TSource<T>; const aComparer: IEqualityComparer<T> = nil): boolean; inline;

    /// <summary>Randomly permutes the elements of a source.</summary>
    function Shuffle: TCollect<T>; inline;

    /// <summary>Returns the only element, or None if the collection does not contain exactly one element.</summary>
    function Single: TOption<T>; overload; inline;

    /// <summary>Returns the only matching element, or None if zero or multiple elements match.</summary>
    /// <param name="aPredicate">The selection predicate.</param>
    /// <exception cref="EEnsureError">The predicate is nil.</exception>
    function Single(const aPredicate: TConstPredicate<T>): TOption<T>; overload; inline;

    /// <summary>Discards a specified number of leading elements.</summary>
    /// <param name="aCount">The requested number of elements, must be nonnegative.</param>
    /// <exception cref="EEnsureError">The count is negative.</exception>
    function Skip(const aCount: integer): TCollect<T>; inline;

    /// <summary>Discards a specified number of trailing elements.</summary>
    /// <param name="aCount">The requested number of elements, must be nonnegative.</param>
    /// <exception cref="EEnsureError">The count is negative.</exception>
    function SkipLast(const aCount: integer): TCollect<T>; inline;

    /// <summary>Discards leading elements while a predicate succeeds.</summary>
    /// <param name="aPredicate">The condition to evaluate for an element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function SkipWhile(const aPredicate: TConstPredicate<T>): TCollect<T>; inline;

    /// <summary>Returns a sorted copy of the elements using the requested ordering.</summary>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    function Sort(const aComparer: IComparer<T> = nil): TCollect<T>; inline;

    /// <summary>Returns a copy sorted by key, preserving the order of elements with equal keys.</summary>
    /// <param name="aKeySelector">Selects the key for each element.</param>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    /// <exception cref="EEnsureError">The key selector is not assigned.</exception>
    function SortBy<K>(const aKeySelector: TConstFunc<T,K>; const aComparer: IComparer<K> = nil): TCollect<T>; inline;

    /// <summary>Returns a sorted copy that preserves the relative order of equal elements.</summary>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    function StableSort(const aComparer: IComparer<T> = nil): TCollect<T>; inline;

    /// <summary>Determines whether a sequence begins with a specified pattern.</summary>
    /// <param name="aPattern">The prefix to match.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    function StartsWith(const aPattern: TSpan<T>; const aComparer: IEqualityComparer<T> = nil): boolean; inline;

    /// <summary>Copies the requested range into an independent collection.</summary>
    /// <param name="aStartIndex">The zero-based start position. Negative positions count back from the end.</param>
    /// <param name="aLength">The maximum number of elements to include. A nonpositive length selects none.</param>
    function Sub(const aStartIndex: integer = 0; const aLength: integer = MaxInt): TCollect<T>; overload; inline;

    /// <summary>Copies the elements at the requested positions in the order given.</summary>
    /// <param name="aIndices">
    ///   Zero-based positions to copy, in the order requested. Repeated positions are allowed.
    /// </param>
    /// <exception cref="EEnsureError">An index is outside the source.</exception>
    function Sub(const aIndices: array of integer): TCollect<T>; overload;

    /// <summary>Computes the distinct elements present in exactly one source.</summary>
    /// <param name="aSource">The second source.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    /// <exception cref="EEnsureError">The required size exceeds the supported integer range.</exception>
    function SymmetricDifference(
      const aSource: TSource<T>;
      const aComparer: IEqualityComparer<T> = nil): TCollect<T>; inline;

    /// <summary>Retains a specified number of leading elements.</summary>
    /// <param name="aCount">The requested number of elements, must be nonnegative.</param>
    /// <exception cref="EEnsureError">The count is negative.</exception>
    function Take(const aCount: integer): TCollect<T>; inline;

    /// <summary>Retains a specified number of trailing elements.</summary>
    /// <param name="aCount">The requested number of elements, must be nonnegative.</param>
    /// <exception cref="EEnsureError">The count is negative.</exception>
    function TakeLast(const aCount: integer): TCollect<T>; inline;

    /// <summary>Retains leading elements while a predicate succeeds.</summary>
    /// <param name="aPredicate">The condition to evaluate for an element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function TakeWhile(const aPredicate: TConstPredicate<T>): TCollect<T>; inline;

    /// <summary>
    ///   Transforms the entire collection and uses the complete array returned by the function without copying it.
    /// </summary>
    /// <param name="aFunc">Receives the source view and returns a view of an entire array.</param>
    /// <exception cref="EEnsureError">The function is nil or its result does not cover an entire array.</exception>
    function SequenceTransform<R>(const aFunc: TConstFunc<TIndex<T>, TIndex<R>>): TCollect<R>; inline;

    /// <summary>Applies a function to the whole collection and copies the resulting elements.</summary>
    /// <param name="aFunc">Receives the source view and returns the elements to copy.</param>
    /// <exception cref="EEnsureError">The transformation function is not assigned.</exception>
    function Transform<R>(const aFunc: TConstFunc<TIndex<T>, TIndex<R>>): TCollect<R>; inline;

    /// <summary>Computes the distinct elements present in either source.</summary>
    /// <param name="aSource">The second source.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    /// <exception cref="EEnsureError">The required size exceeds the supported integer range.</exception>
    function Union(const aSource: TSource<T>; const aComparer: IEqualityComparer<T> = nil): TCollect<T>; inline;

    /// <summary>Returns read-only windows over the source, advancing by the requested step.</summary>
    /// <param name="aSize">The maximum number of elements in each window. Must be positive.</param>
    /// <param name="aStep">
    ///   The distance between successive window starting indices. Must be positive. Defaults to one.
    /// </param>
    /// <param name="aPartial">
    ///   Whether to include partial windows containing fewer than aSize elements. Defaults to False.
    /// </param>
    /// <exception cref="EEnsureError">The window size or step is not positive.</exception>
    function Window(
      const aSize: integer;
      const aStep: integer = 1;
      const aPartial: boolean = False): TSequence<TSpan<T>>; inline;

    /// <summary>Combines corresponding elements in order, stopping when the shorter input ends.</summary>
    /// <param name="aSecond">The second source.</param>
    /// <param name="aFunc">Combines elements at the same position in each source.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Zip<U, R>(const aSecond: TSource<U>; const aFunc: TConstFunc<T, U, R>): TCollect<R>; inline;
  end;

  /// <summary>Provides ordered enumeration of a collection.</summary>
  TCollectEnumerable<T> = class(TEnumerable<T>)
  strict private
    fCollect: TCollect<T>;
  protected
    function DoGetEnumerator: TEnumerator<T>; override;
  public
    /// <summary>Creates an enumerable over the supplied elements without copying them.</summary>
    /// <param name="aCollect">The collection to enumerate.</param>
    constructor Create(const aCollect: TCollect<T>);
  end;

  {$endregion}

  {$region 'TCx'}

  /// <summary>Provides operations for generating, searching, combining and reshaping collections.</summary>
  /// <remarks>
  ///   Operations on writable slices can change the original elements. The caller retains ownership of objects
  ///   in the collection.
  /// </remarks>
  TCx = class sealed
  private
    class function CreateIndices(const aCount: integer): TInts; static;

    class function Interpolate(const aLow, aHigh: double; const aIndex, aCount: integer): double; static; inline;

    class procedure ShuffleItems<T>(var aItems: TArray<T>); static;

    class procedure NormaliseRange(const aCount: integer; var aStartIndex, aLength: integer); static;

    class function NormaliseOffset(const aCount, aOffset: integer): integer; static; inline;

    class function SortIndicesBy<T,K>(
      const aSource: TSource<T>;
      const aKeySelector: TConstFunc<T,K>;
      const aComparer: IComparer<K>): TArray<integer>; static;

    class function IsWorse<T>(
      const aLeft, aRight: TSelectionEntry<T>;
      const aDescending: boolean;
      const aComparer: IComparer<T>): boolean; static; inline;

    class function IsWorseBy<T, K>(
      const aLeft, aRight: TKeyedSelectionEntry<T, K>;
      const aDescending: boolean;
      const aComparer: IComparer<K>): boolean; static; inline;

    class function SelectN<T>(
      const aSource: TSource<T>;
      const aCount: integer;
      const aDescending: boolean;
      const aComparer: IComparer<T>): TSequence<T>; static;

    class function SelectNBy<T, K>(
      const aSource: TSource<T>;
      const aCount: integer;
      const aKeySelector: TConstFunc<T, K>;
      const aDescending: boolean;
      const aComparer: IComparer<K>): TSequence<T>; static;

    class procedure SiftDown<T>(
      var aHeap: TArray<TSelectionEntry<T>>;
      const aHeapCount: integer;
      const aIndex: integer;
      const aDescending: boolean;
      const aComparer: IComparer<T>); static;

    class procedure SiftDownBy<T, K>(
      var aHeap: TArray<TKeyedSelectionEntry<T, K>>;
      const aHeapCount: integer;
      const aIndex: integer;
      const aDescending: boolean;
      const aComparer: IComparer<K>); static;
  public
    /// <summary>Returns the first index of an adjacent matching pair, or -1 if no pair matches.</summary>
    /// <param name="aSource">The source to search.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    class function AdjacentFind<T>(
      const aSource: TSource<T>;
      const aComparer: IEqualityComparer<T> = nil): integer; overload; static;

    /// <summary>Returns the first index of an adjacent matching pair, or -1 if no pair matches.</summary>
    /// <param name="aSource">The source to search.</param>
    /// <param name="aPredicate">
    ///   The predicate evaluated against consecutive elements, with the earlier element supplied as the first
    ///   argument. The predicate must be assigned.
    /// </param>
    /// <exception cref="EEnsureError">The predicate is nil.</exception>
    class function AdjacentFind<T>(
      const aSource: TSource<T>;
      const aPredicate: TConstPredicate<T,T>): integer; overload; static;

    /// <summary>Aggregates collection elements by projected key using a common initial accumulator value.</summary>
    /// <param name="aSource">The source of elements to aggregate.</param>
    /// <param name="aKeySelector">Selects the key for each element.</param>
    /// <param name="aSeed">The initial accumulator value for each distinct key.</param>
    /// <param name="aFunc">The function reducing an accumulator and an element to an updated accumulator.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    /// <exception cref="EEnsureError">The key selector or the function is nil.</exception>
    /// <remarks>The caller must free the returned dictionary.</remarks>
    class function AggregateBy<T, K, R>(
      const aSource: TSource<T>;
      const aKeySelector: TConstFunc<T, K>;
      const aSeed: R;
      const aFunc: TConstFunc<R, T, R>;
      const aComparer: IEqualityComparer<K> = nil
    ): TDictionary<K, R>; overload; static;

    /// <summary>
    ///   Aggregates collection elements by projected key using a per-key accumulator initialisation function.
    /// </summary>
    /// <param name="aSource">The source of elements to aggregate.</param>
    /// <param name="aKeySelector">Selects the key for each element.</param>
    /// <param name="aSeedFactory">
    ///   The function producing the initial accumulator for each newly encountered key.
    /// </param>
    /// <param name="aFunc">The function reducing an accumulator and an element to an updated accumulator.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    /// <exception cref="EEnsureError">The key selector, the seed factory or the function is nil.</exception>
    /// <remarks>The caller must free the returned dictionary.</remarks>
    class function AggregateBy<T, K, R>(
      const aSource: TSource<T>;
      const aKeySelector: TConstFunc<T, K>;
      const aSeedFactory: TConstFunc<K, R>;
      const aFunc: TConstFunc<R, T, R>;
      const aComparer: IEqualityComparer<K> = nil
    ): TDictionary<K, R>; overload; static;

    /// <summary>Tests whether every element satisfies a predicate.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aPredicate">The condition to evaluate for an element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    class function All<T>(const aSource: TSource<T>; const aPredicate: TConstPredicate<T>): boolean; overload; static;

    /// <summary>Tests whether every element satisfies a predicate.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aPredicate">The condition to evaluate for an element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    class function All<T>(const aSource: array of T; const aPredicate: TConstPredicate<T>): boolean; overload; static;

    /// <summary>Tests whether at least one element satisfies a predicate.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aPredicate">The condition to evaluate for an element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    class function Any<T>(const aSource: TSource<T>; const aPredicate: TConstPredicate<T>): boolean; overload; static;

    /// <summary>Tests whether at least one element satisfies a predicate.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aPredicate">The condition to evaluate for an element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    class function Any<T>(const aSource: array of T; const aPredicate: TConstPredicate<T>): boolean; overload; static;

    /// <summary>
    ///   Returns first-source elements whose keys do not occur in the second source, preserving encounter order
    ///   and multiplicity.
    /// </summary>
    /// <param name="aSource">The elements to process.</param>
    /// <param name="aOther">The other collection to process.</param>
    /// <param name="aKeySelector">Selects the key for each element.</param>
    /// <param name="aOtherKeySelector">Selects the key for each element of the other collection.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    class function AntiJoin<T,U,K>(
      const aSource: TSource<T>;
      const aOther: TSource<U>;
      const aKeySelector: TConstFunc<T,K>;
      const aOtherKeySelector: TConstFunc<U,K>;
      const aComparer: IEqualityComparer<K> = nil): TSequence<T>; static;

    /// <summary>Returns the arithmetic mean, or None when the source is empty.</summary>
    /// <param name="aSource">The source elements.</param>
    class function Average(const aSource: TSource<integer>): TOption<double>; overload; static;

    /// <summary>Returns the arithmetic mean, or None when the source is empty.</summary>
    /// <param name="aSource">The source elements.</param>
    class function Average(const aSource: array of integer): TOption<double>; overload; static;

    /// <summary>Returns the arithmetic mean, or None when the source is empty.</summary>
    /// <param name="aSource">The source elements.</param>
    class function Average(const aSource: TSource<double>): TOption<double>; overload; static;

    /// <summary>Returns the arithmetic mean, or None when the source is empty.</summary>
    /// <param name="aSource">The source elements.</param>
    class function Average(const aSource: array of double): TOption<double>; overload; static;

    /// <summary>Searches sorted elements and returns the first matching index, or -1 if absent.</summary>
    /// <param name="aSource">The sorted source to search.</param>
    /// <param name="aItem">The item to search for.</param>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    /// <remarks>The source must already be sorted using the same ordering.</remarks>
    class function BinarySearch<T>(
      const aSource: TSource<T>;
      const aItem: T;
      const aComparer: IComparer<T> = nil): integer; static;

    /// <summary>Searches elements sorted by key and returns the first matching index, or -1 if absent.</summary>
    /// <param name="aSource">The elements to process.</param>
    /// <param name="aKey">The key to locate.</param>
    /// <param name="aKeySelector">Selects the key for each element.</param>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    /// <remarks>The source must already be sorted using the same ordering.</remarks>
    class function BinarySearchBy<T, K>(
      const aSource: TSource<T>;
      const aKey: K;
      const aKeySelector: TConstFunc<T, K>;
      const aComparer: IComparer<K> = nil): integer; static;

    /// <summary>
    ///   Selects the specified number of smallest elements from the source according to the supplied comparer.
    /// </summary>
    /// <param name="aSource">The source of elements to select from.</param>
    /// <param name="aCount">The maximum number of elements to select.</param>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    /// <exception cref="EEnsureError">The count is negative.</exception>
    class function BottomN<T>(
      const aSource: TSource<T>;
      const aCount: integer;
      const aComparer: IComparer<T> = nil): TSequence<T>; static;

    /// <summary>
    ///   Selects the specified number of elements having the least projected keys according to the supplied
    ///   comparer.
    /// </summary>
    /// <param name="aSource">The source of elements to select from.</param>
    /// <param name="aCount">The maximum number of elements to select.</param>
    /// <param name="aKeySelector">Selects the key for each element.</param>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    /// <exception cref="EEnsureError">The count is negative or the key selector is nil.</exception>
    class function BottomNBy<T, K>(
      const aSource: TSource<T>;
      const aCount: integer;
      const aKeySelector: TConstFunc<T, K>;
      const aComparer: IComparer<K> = nil): TSequence<T>; static;

    /// <summary>
    ///   Performs a checked cast of each object reference in the source to the specified target class type.
    /// </summary>
    /// <param name="aSource">The source collection.</param>
    /// <exception cref="EInvalidCast">A non-nil object is not compatible with the target class type.</exception>
    class function Cast<T: class; R: class>(const aSource: TSource<T>): TSequence<R>; static;

    /// <summary>Applies the function to each element and keeps only results that contain a value.</summary>
    /// <param name="aSource">The source collection.</param>
    /// <param name="aFunc">Returns a value to keep or None to skip the element.</param>
    /// <exception cref="EEnsureError">The function is nil.</exception>
    class function Choose<T, R>(
      const aSource: TSource<T>;
      const aFunc: TConstFunc<T, TOption<R>>): TSequence<R>; overload; static;

    /// <summary>Applies the function to each element and keeps only results that contain a value.</summary>
    /// <param name="aSource">The source open array.</param>
    /// <param name="aFunc">Returns a value to keep or None to skip the element.</param>
    /// <exception cref="EEnsureError">The function is nil.</exception>
    class function Choose<T, R>(
      const aSource: array of T;
      const aFunc: TConstFunc<T, TOption<R>>): TSequence<R>; overload; static;

    /// <summary>Divides the source into consecutive read-only views, with a shorter final view if necessary.</summary>
    /// <param name="aSource">The source span.</param>
    /// <param name="aSize">The maximum number of elements per chunk.</param>
    /// <exception cref="EEnsureError">The chunk size is not positive.</exception>
    class function Chunk<T>(const aSource: TSpan<T>; const aSize: integer): TSequence<TSpan<T>>; static;

    /// <summary>
    ///   Pairs each element with every element of the other collection and keeps only results that contain a
    ///   value.
    /// </summary>
    /// <param name="aSource">The elements to process.</param>
    /// <param name="aOther">The other collection to process.</param>
    /// <param name="aPredicateMapper">Returns a value for each pair to include, or None to omit the pair.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    class function Combine<T,U,R>(
      const aSource: TSource<T>;
      const aOther: TSource<U>;
      const aPredicateMapper: TConstFunc<T,U,TOption<R>>
    ): TSequence<R>; static;

    /// <summary>Returns the length of the common prefix shared by two sources.</summary>
    /// <param name="aFirst">The first source.</param>
    /// <param name="aSecond">The second source.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    class function CommonPrefixLength<T>(
      const aFirst, aSecond: TSource<T>;
      const aComparer: IEqualityComparer<T> = nil): integer; static;

    /// <summary>Returns the length of the common suffix shared by two sources.</summary>
    /// <param name="aFirst">The first source.</param>
    /// <param name="aSecond">The second source.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    class function CommonSuffixLength<T>(
      const aFirst, aSecond: TSource<T>;
      const aComparer: IEqualityComparer<T> = nil): integer; static;

    /// <summary>Appends the second collection to the first, preserving order and duplicates.</summary>
    /// <param name="aFirst">The first source.</param>
    /// <param name="aSecond">The second source.</param>
    /// <exception cref="EEnsureError">The required size exceeds the supported integer range.</exception>
    class function Concat<T>(const aFirst, aSecond: TSource<T>): TSequence<T>; overload; static;

    /// <summary>Appends the second collection to the first, preserving order and duplicates.</summary>
    /// <param name="aFirst">The first source.</param>
    /// <param name="aSecond">The second source.</param>
    /// <exception cref="EEnsureError">The required size exceeds the supported integer range.</exception>
    class function Concat<T>(const aFirst: TSource<T>; const aSecond: array of T): TSequence<T>; overload; static;

    /// <summary>Appends the second collection to the first, preserving order and duplicates.</summary>
    /// <param name="aFirst">The first source.</param>
    /// <param name="aSecond">The second source.</param>
    /// <exception cref="EEnsureError">The required size exceeds the supported integer range.</exception>
    class function Concat<T>(const aFirst: array of T; const aSecond: TSource<T>): TSequence<T>; overload; static;

    /// <summary>Returns True if any element equals the requested value.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aItem">The value to search for.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    class function Contains<T>(
      const aSource: TSource<T>;
      const aItem: T;
      const aComparer: IEqualityComparer<T> = nil): boolean; overload; static; inline;

    /// <summary>Returns True if any element equals the requested value.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aItem">The value to search for.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    class function Contains<T>(
      const aSource: array of T;
      const aItem: T;
      const aComparer: IEqualityComparer<T> = nil): boolean; overload; static;

    /// <summary>Copies the source into a destination slice of the same length.</summary>
    /// <param name="aDestination">The writable destination slice.</param>
    /// <param name="aSource">The source collection.</param>
    /// <exception cref="EEnsureError">The source and destination have different lengths.</exception>
    class procedure CopyFromIn<T>(const aDestination: TSlice<T>; const aSource: TSource<T>); static;

    /// <summary>Returns a dictionary containing the number of elements for each key.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aKeySelector">Selects the key for each element.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    /// <remarks>The caller must free the returned dictionary.</remarks>
    class function CountBy<T, K>(
      const aSource: TSource<T>;
      const aKeySelector: TConstFunc<T, K>;
      const aComparer: IEqualityComparer<K> = nil
      ): TDictionary<K, integer>; static;

    /// <summary>Counts the occurrences of a specified value in the source.</summary>
    /// <param name="aSource">The source collection.</param>
    /// <param name="aItem">The value to count.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    class function CountOf<T>(
      const aSource: TSource<T>;
      const aItem: T;
      const aComparer: IEqualityComparer<T> = nil): integer; static;

    /// <summary>Counts the elements of the source that satisfy a predicate.</summary>
    /// <param name="aSource">The source collection.</param>
    /// <param name="aPredicate">The predicate used to test each element.</param>
    /// <exception cref="EEnsureError">The predicate is nil.</exception>
    class function CountWhere<T>(const aSource: TSource<T>; const aPredicate: TConstPredicate<T>): integer; static;

    /// <summary>
    ///   Produces the Cartesian product of two sources, transforming every pair through a result selector.
    /// </summary>
    /// <param name="aSource">The elements to process.</param>
    /// <param name="aOther">The other collection to process.</param>
    /// <param name="aResultSelector">Builds a result from the paired inputs.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    class function CrossJoin<T,U,R>(
      const aSource: TSource<T>;
      const aOther: TSource<U>;
      const aResultSelector: TConstFunc<T,U,R>): TSequence<R>; static;

    /// <summary>Repeats a source cyclically to produce a specified number of elements.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aCount">The requested number of elements, must be nonnegative.</param>
    /// <exception cref="EEnsureError">
    ///   The count is negative. A positive count is requested from an empty source.
    /// </exception>
    class function Cycle<T>(const aSource: TSource<T>; const aCount: integer): TSequence<T>; overload; static;

    /// <summary>Repeats a source cyclically to produce a specified number of elements.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aCount">The requested number of elements, must be nonnegative.</param>
    /// <exception cref="EEnsureError">
    ///   The count is negative. A positive count is requested from an empty source.
    /// </exception>
    class function Cycle<T>(const aSource: array of T; const aCount: integer): TSequence<T>; overload; static;

    /// <summary>Computes the distinct elements of the first source absent from the second.</summary>
    /// <param name="aFirst">The first source.</param>
    /// <param name="aSecond">The second source.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    class function Difference<T>(
      const aFirst, aSecond: TSource<T>;
      const aComparer: IEqualityComparer<T> = nil):
      TSequence<T>; overload; static;

    /// <summary>Computes the distinct elements of the first source absent from the second.</summary>
    /// <param name="aFirst">The first source.</param>
    /// <param name="aSecond">The second source.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    class function Difference<T>(
      const aFirst: TSource<T>;
      const aSecond: array of T;
      const aComparer: IEqualityComparer<T> = nil):
      TSequence<T>; overload; static;

    /// <summary>Computes the distinct elements of the first source absent from the second.</summary>
    /// <param name="aFirst">The first source.</param>
    /// <param name="aSecond">The second source.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    class function Difference<T>(
      const aFirst: array of T;
      const aSecond: TSource<T>;
      const aComparer: IEqualityComparer<T> = nil):
      TSequence<T>; overload; static;

    /// <summary>Returns the difference of two sources by projected key.</summary>
    /// <param name="aFirst">The first input collection.</param>
    /// <param name="aSecond">The second input collection.</param>
    /// <param name="aKeySelector">Selects the key for each element.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    class function DifferenceBy<T, K>(
      const aFirst, aSecond: TSource<T>;
      const aKeySelector: TConstFunc<T, K>;
      const aComparer: IEqualityComparer<K> = nil): TSequence<T>; static;

    /// <summary>Keeps the first occurrence of each distinct value in source order.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    class function Distinct<T>(
      const aSource: TSource<T>;
      const aComparer: IEqualityComparer<T> = nil): TSequence<T>; overload; static;

    /// <summary>Keeps the first occurrence of each distinct value in source order.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    class function Distinct<T>(
      const aSource: array of T;
      const aComparer: IEqualityComparer<T> = nil): TSequence<T>; overload; static;

    /// <summary>Keeps the first element for each distinct key in source order.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aKeySelector">Selects the key for each element.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    class function DistinctBy<T, K>(
      const aSource: TSource<T>;
      const aKeySelector: TConstFunc<T, K>;
      const aComparer: IEqualityComparer<K> = nil
      ): TSequence<T>; overload; static;

    /// <summary>
    ///   Creates a sequence containing the first element of each consecutive run of equivalent elements.
    /// </summary>
    /// <param name="aSource">The source collection.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    class function DistinctAdjacent<T>(
      const aSource: TSource<T>;
      const aComparer: IEqualityComparer<T> = nil): TSequence<T>; static;

    /// <summary>
    ///   Returns the first element of each consecutive run of elements whose projected keys are equivalent.
    /// </summary>
    /// <param name="aSource">The source to process.</param>
    /// <param name="aKeySelector">Selects the key for each element.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    class function DistinctAdjacentBy<T, K>(
      const aSource: TSource<T>;
      const aKeySelector: TConstFunc<T, K>;
      const aComparer: IEqualityComparer<K> = nil): TSequence<T>; static;

    /// <summary>Determines whether a sequence ends with a specified pattern.</summary>
    /// <param name="aSource">The source collection.</param>
    /// <param name="aPattern">The suffix to match.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    class function EndsWith<T>(
      const aSource, aPattern: TSpan<T>;
      const aComparer: IEqualityComparer<T> = nil): boolean; static;

    /// <summary>
    ///   Returns the range of matching elements with an inclusive lower bound and an exclusive upper bound.
    /// </summary>
    /// <param name="aSource">The elements to process.</param>
    /// <param name="aValue">The value to compare.</param>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    /// <remarks>The source must already be sorted using the same ordering.</remarks>
    class function EqualRange<T>(
      const aSource: TSource<T>;
      const aValue: T;
      const aComparer: IComparer<T> = nil): TIndexRange; static;

    /// <summary>Excludes all elements present in the second source, preserving order and remaining duplicates.</summary>
    class function Exclude<T>(
      const aSource, aOther: TSource<T>;
      const aComparer: IEqualityComparer<T> = nil): TSequence<T>; static;

    /// <summary>Assigns the specified value to every element within the slice.</summary>
    /// <param name="aSource">The writable source slice.</param>
    /// <param name="aValue">The value to assign to each element.</param>
    class procedure FillIn<T>(const aSource: TSlice<T>; const aValue: T); static;

    /// <summary>Fills the slice with values produced by a generator.</summary>
    /// <param name="aSource">The writable source slice.</param>
    /// <param name="aGenerator">The value generator.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    class procedure FillWithIn<T>(const aSource: TSlice<T>; const aGenerator: TConstFunc<integer,T>); static;

    /// <summary>Returns the index of the first matching element, or -1 if none match.</summary>
    /// <param name="aSource">The source collection.</param>
    /// <param name="aPredicate">The condition to evaluate.</param>
    /// <exception cref="EEnsureError">The predicate is nil.</exception>
    class function FindIndex<T>(
      const aSource: TSource<T>;
      const aPredicate: TConstPredicate<T>): integer; overload; static;

    /// <summary>Returns the index of the first matching element, or -1 if none match.</summary>
    /// <param name="aSource">The source open array.</param>
    /// <param name="aPredicate">The condition to evaluate.</param>
    /// <exception cref="EEnsureError">The predicate is nil.</exception>
    class function FindIndex<T>(
      const aSource: array of T;
      const aPredicate: TConstPredicate<T>): integer; overload; static;

    /// <summary>Returns the index of the last matching element, or -1 if none match.</summary>
    /// <param name="aSource">The source collection.</param>
    /// <param name="aPredicate">The condition to evaluate.</param>
    /// <exception cref="EEnsureError">The predicate is nil.</exception>
    class function FindLastIndex<T>(
      const aSource: TSource<T>;
      const aPredicate: TConstPredicate<T>): integer; overload; static;

    /// <summary>Returns the index of the last matching element, or -1 if none match.</summary>
    /// <param name="aSource">The source open array.</param>
    /// <param name="aPredicate">The condition to evaluate.</param>
    /// <exception cref="EEnsureError">The predicate is nil.</exception>
    class function FindLastIndex<T>(
      const aSource: array of T;
      const aPredicate: TConstPredicate<T>): integer; overload; static;

    /// <summary>Returns the first value produced by the function, skipping empty options.</summary>
    /// <param name="aSource">The source collection.</param>
    /// <param name="aFunc">The projection returning an optional value for each examined element.</param>
    /// <exception cref="EEnsureError">The function is nil.</exception>
    class function FindMap<T, R>(
      const aSource: TSource<T>;
      const aFunc: TConstFunc<T, TOption<R>>): TOption<R>; overload; static;

    /// <summary>Returns the first value produced by the function, skipping empty options.</summary>
    /// <param name="aSource">The source open array.</param>
    /// <param name="aFunc">The projection returning an optional value for each examined element.</param>
    /// <exception cref="EEnsureError">The function is nil.</exception>
    class function FindMap<T, R>(
      const aSource: array of T;
      const aFunc: TConstFunc<T, TOption<R>>): TOption<R>; overload; static;

    /// <summary>Returns the first element, or None if the collection is empty.</summary>
    /// <param name="aSource">The source elements.</param>
    class function First<T>(const aSource: TSource<T>): TOption<T>; overload; static;

    /// <summary>Returns the first matching element, or None if nothing matches.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aPredicate">The condition to evaluate for an element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    class function First<T>(
      const aSource: TSource<T>;
      const aPredicate: TConstPredicate<T>): TOption<T>; overload; static;

    /// <summary>Returns the first matching element, or None if nothing matches.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aPredicate">The condition to evaluate for an element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    class function First<T>(
      const aSource: array of T;
      const aPredicate: TConstPredicate<T>): TOption<T>; overload; static;

    /// <summary>Transforms each element into a collection and joins the results in source order.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aFunc">Returns the elements to include for each input.</param>
    /// <exception cref="EEnsureError">
    ///   A required callback is nil. The required size exceeds the supported integer range.
    /// </exception>
    class function FlatMap<T, R>(
      const aSource: TSource<T>;
      const aFunc: TConstFunc<T, TArray<R>>): TSequence<R>; overload; static;

    /// <summary>Transforms each element into a collection and joins the results in source order.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aFunc">Returns the elements to include for each input.</param>
    /// <exception cref="EEnsureError">
    ///   A required callback is nil. The required size exceeds the supported integer range.
    /// </exception>
    class function FlatMap<T, R>(
      const aSource: array of T;
      const aFunc: TConstFunc<T, TArray<R>>): TSequence<R>; overload; static;

    /// <summary>Concatenates a span of spans into a single sequence.</summary>
    /// <param name="aSource">The span of source spans.</param>
    /// <exception cref="EEnsureError">The combined element count exceeds MaxInt.</exception>
    class function Flatten<T>(const aSource: TSpan<TSpan<T>>): TSequence<T>; overload; static;

    /// <summary>Concatenates an open array of spans into a single sequence.</summary>
    /// <param name="aSource">The open array of source spans.</param>
    /// <exception cref="EEnsureError">The combined element count exceeds MaxInt.</exception>
    class function Flatten<T>(const aSource: array of TSpan<T>): TSequence<T>; overload; static;

    /// <summary>Invokes an action for each element in forward order.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aAction">The action to invoke for each element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    class procedure ForEach<T>(const aSource: TSource<T>; const aAction: TConstProc<T>); overload; static;

    /// <summary>Invokes an action for each element in forward order.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aAction">The action to invoke for each element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    class procedure ForEach<T>(const aSource: array of T; const aAction: TConstProc<T>); overload; static;

    /// <summary>
    ///   Performs a full outer equijoin, preserving matching pairs and unmatched elements from both sources.
    /// </summary>
    /// <param name="aSource">The elements to process.</param>
    /// <param name="aOther">The other collection to process.</param>
    /// <param name="aKeySelector">Selects the key for each element.</param>
    /// <param name="aOtherKeySelector">Selects the key for each element of the other collection.</param>
    /// <param name="aResultSelector">Builds a result from the paired inputs.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    class function FullJoin<T,U,K,R>(
      const aSource: TSource<T>;
      const aOther: TSource<U>;
      const aKeySelector: TConstFunc<T,K>;
      const aOtherKeySelector: TConstFunc<U,K>;
      const aResultSelector: TConstFunc<TOption<T>,TOption<U>,R>;
      const aComparer: IEqualityComparer<K> = nil): TSequence<R>; static;

    /// <summary>Groups consecutive equivalent elements into contiguous, read-only spans.</summary>
    /// <param name="aSource">The source span.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    class function GroupAdjacent<T>(
      const aSource: TSpan<T>;
      const aComparer: IEqualityComparer<T> = nil):
      TSequence<TSpan<T>>; static;

    /// <summary>Groups consecutive elements with equivalent projected keys into contiguous, read-only spans.</summary>
    /// <param name="aSource">The source span.</param>
    /// <param name="aKeySelector">Selects the key for each element.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    /// <exception cref="EEnsureError">The key selector is not assigned.</exception>
    class function GroupAdjacentBy<T,K>(
      const aSource: TSpan<T>;
      const aKeySelector: TConstFunc<T,K>;
      const aComparer: IEqualityComparer<K> = nil):
      TSequence<TSpan<T>>; static;

    /// <summary>Groups elements into lists by key and returns the lists in a dictionary.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aKeySelector">Selects the key for each element.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    /// <remarks>The caller must free the returned dictionary. The dictionary owns the lists it contains.</remarks>
    class function GroupBy<T, K>(
      const aSource: TSource<T>;
      const aKeySelector: TConstFunc<T, K>;
      const aComparer: IEqualityComparer<K> = nil
    ): TObjectDictionary<K, TList<T>>; overload; static;

    /// <summary>
    ///   Correlates each element of a source with a sequence of matching elements from another source.
    /// </summary>
    /// <param name="aSource">The elements to process.</param>
    /// <param name="aOther">The other collection to process.</param>
    /// <param name="aKeySelector">Selects the key for each element.</param>
    /// <param name="aOtherKeySelector">Selects the key for each element of the other collection.</param>
    /// <param name="aResultSelector">Builds a result from the paired inputs.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    class function GroupJoin<T,U,K,R>(
      const aSource: TSource<T>;
      const aOther: TSource<U>;
      const aKeySelector: TConstFunc<T,K>;
      const aOtherKeySelector: TConstFunc<U,K>;
      const aResultSelector: TConstFunc<T,TSequence<U>,R>;
      const aComparer: IEqualityComparer<K> = nil
    ): TSequence<R>; static;

    /// <summary>Computes a result at each position using the index and the complete source view.</summary>
    /// <param name="aSource">The source collection.</param>
    /// <param name="aFunc">Computes a value from the current position and the indexed source.</param>
    /// <exception cref="EEnsureError">The projection is nil.</exception>
    class function IndexMap<T, R>(
      const aSource: TSource<T>;
      const aFunc: TConstFunc<TIndex<T>, integer, R>):
      TSequence<R>; overload; static;

    /// <summary>Returns the first index of the requested value, or -1 if absent.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aItem">The value to search for.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    class function IndexOf<T>(
      const aSource: TSource<T>;
      const aItem: T;
      const aComparer: IEqualityComparer<T> = nil): integer; overload; static;

    /// <summary>Returns the first index of the requested value, or -1 if absent.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aItem">The value to search for.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    class function IndexOf<T>(
      const aSource: array of T;
      const aItem: T;
      const aComparer: IEqualityComparer<T> = nil): integer; overload; static;

    /// <summary>Finds the first contiguous occurrence of a pattern.</summary>
    /// <param name="aSource">The source collection.</param>
    /// <param name="aPattern">The pattern to find.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    class function IndexOfSequence<T>(
      const aSource, aPattern: TSource<T>;
      const aComparer: IEqualityComparer<T> = nil): integer; static;

    /// <summary>
    ///   Combines two spans by alternating their elements, beginning with the first span and preserving any
    ///   remaining elements of either span.
    /// </summary>
    /// <param name="aFirst">The first source span.</param>
    /// <param name="aSecond">The second source span.</param>
    /// <exception cref="EEnsureError">The combined element count exceeds MaxInt.</exception>
    class function Interleave<T>(const aFirst, aSecond: TSpan<T>): TSequence<T>; overload; static;

    /// <summary>
    ///   Combines a span of source spans by traversing their elements in round-robin order until every source span
    ///   is exhausted.
    /// </summary>
    /// <param name="aSource">The span containing the source spans.</param>
    /// <exception cref="EEnsureError">The combined element count exceeds MaxInt.</exception>
    class function Interleave<T>(const aSource: TSpan<TSpan<T>>): TSequence<T>; overload; static;

    /// <summary>
    ///   Combines an open array of source spans by traversing their elements in round-robin order until every
    ///   source span is exhausted.
    /// </summary>
    /// <param name="aSource">The open array containing the source spans.</param>
    /// <exception cref="EEnsureError">The combined element count exceeds MaxInt.</exception>
    class function Interleave<T>(const aSource: array of TSpan<T>): TSequence<T>; overload; static;

    /// <summary>
    ///   Combines two spans by alternating their elements, beginning with the first span and stopping when either
    ///   span is exhausted.
    /// </summary>
    /// <param name="aFirst">The first source span.</param>
    /// <param name="aSecond">The second source span.</param>
    /// <exception cref="EEnsureError">The result count exceeds MaxInt.</exception>
    class function InterleaveShort<T>(const aFirst, aSecond: TSpan<T>): TSequence<T>; overload; static;

    /// <summary>
    ///   Combines a span of source spans by traversing their elements in round-robin order, stopping when any
    ///   source span is exhausted.
    /// </summary>
    /// <param name="aSource">The span containing the source spans.</param>
    /// <exception cref="EEnsureError">The result count exceeds MaxInt.</exception>
    class function InterleaveShort<T>(const aSource: TSpan<TSpan<T>>): TSequence<T>; overload; static;

    /// <summary>
    ///   Combines an open array of source spans by traversing their elements in round-robin order, stopping when
    ///   any source span is exhausted.
    /// </summary>
    /// <param name="aSource">The open array containing the source spans.</param>
    /// <exception cref="EEnsureError">The result count exceeds MaxInt.</exception>
    class function InterleaveShort<T>(const aSource: array of TSpan<T>): TSequence<T>; overload; static;

    /// <summary>Computes the distinct elements common to both sources.</summary>
    /// <param name="aFirst">The first source.</param>
    /// <param name="aSecond">The second source.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    class function Intersect<T>(
      const aFirst, aSecond: TSource<T>;
      const aComparer: IEqualityComparer<T> = nil):
      TSequence<T>; overload; static;

    /// <summary>Computes the distinct elements common to both sources.</summary>
    /// <param name="aFirst">The first source.</param>
    /// <param name="aSecond">The second source.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    class function Intersect<T>(
      const aFirst: TSource<T>;
      const aSecond: array of T;
      const aComparer: IEqualityComparer<T> = nil):
      TSequence<T>; overload; static;

    /// <summary>Computes the distinct elements common to both sources.</summary>
    /// <param name="aFirst">The first source.</param>
    /// <param name="aSecond">The second source.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    class function Intersect<T>(
      const aFirst: array of T;
      const aSecond: TSource<T>;
      const aComparer: IEqualityComparer<T> = nil):
      TSequence<T>; overload; static;

    /// <summary>Returns the intersection of two sources by projected key.</summary>
    /// <param name="aFirst">The first input collection.</param>
    /// <param name="aSecond">The second input collection.</param>
    /// <param name="aKeySelector">Selects the key for each element.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    class function IntersectBy<T, K>(
      const aFirst, aSecond: TSource<T>;
      const aKeySelector: TConstFunc<T, K>;
      const aComparer: IEqualityComparer<K> = nil): TSequence<T>; static;

    /// <summary>
    ///   Creates a sequence by inserting the specified separator between consecutive elements of the source.
    /// </summary>
    /// <param name="aSource">The source collection.</param>
    /// <param name="aSeparator">The value to insert between elements.</param>
    /// <exception cref="EEnsureError">The result count exceeds MaxInt.</exception>
    class function Intersperse<T>(const aSource: TSource<T>; const aSeparator: T): TSequence<T>; overload; static;

    /// <summary>
    ///   Creates a sequence by inserting a generated separator between consecutive elements of the source, using
    ///   the preceding element to generate each separator.
    /// </summary>
    /// <param name="aSource">The source collection.</param>
    /// <param name="aFactory">
    ///   The function that generates a separator from the source element immediately preceding the insertion
    ///   point.
    /// </param>
    /// <exception cref="EEnsureError">
    ///   The factory is nil, even if the source is empty, or if the result count exceeds MaxInt.
    /// </exception>
    class function Intersperse<T>(
      const aSource: TSource<T>;
      const aFactory: TConstFunc<T, T>): TSequence<T>; overload; static;

    /// <summary>
    ///   Creates a sequence by inserting a generated separator between consecutive elements of the source, using
    ///   both adjacent elements to generate each separator.
    /// </summary>
    /// <param name="aSource">The source collection.</param>
    /// <param name="aFactory">
    ///   The function that generates a separator from the two source elements adjacent to the insertion point,
    ///   receiving the preceding element first and the following element second.
    /// </param>
    /// <exception cref="EEnsureError">
    ///   The factory is nil, even if the source is empty, or if the result count exceeds MaxInt.
    /// </exception>
    class function Intersperse<T>(
      const aSource: TSource<T>;
      const aFactory: TConstFunc<T, T, T>): TSequence<T>; overload; static;

    /// <summary>Determines whether the source is partitioned according to a predicate.</summary>
    /// <param name="aSource">The source to examine.</param>
    /// <param name="aPredicate">The predicate defining the partition. The predicate must be assigned.</param>
    /// <exception cref="EEnsureError">The predicate is nil.</exception>
    class function IsPartitioned<T>(
      const aSource: TSource<T>;
      const aPredicate: TConstPredicate<T>): boolean; static;

    /// <summary>
    ///   Determines whether two sources contain equivalent elements with identical multiplicities, irrespective of
    ///   their ordering.
    /// </summary>
    /// <param name="aFirst">The first source to compare.</param>
    /// <param name="aSecond">The second source to compare.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    class function IsPermutation<T>(
      const aFirst, aSecond: TSource<T>;
      const aComparer: IEqualityComparer<T> = nil): boolean; static;

    /// <summary>Determines whether the source elements are ordered according to the specified comparer.</summary>
    /// <param name="aSource">The source collection to examine.</param>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    class function IsSorted<T>(
      const aSource: TSource<T>;
      const aComparer: IComparer<T> = nil): boolean; overload; static;

    /// <summary>Determines whether a source is ordered by projected keys.</summary>
    /// <param name="aSource">The elements to process.</param>
    /// <param name="aKeySelector">Selects the key for each element.</param>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    class function IsSortedBy<T, K>(
      const aSource: TSource<T>;
      const aKeySelector: TConstFunc<T, K>;
      const aComparer: IComparer<K> = nil): boolean; static;

    /// <summary>
    ///   Determines whether every distinct element of the first source is contained in the second source.
    /// </summary>
    /// <param name="aFirst">The source to test for inclusion.</param>
    /// <param name="aSecond">The source to test against.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    class function IsSubsetOf<T>(
      const aFirst, aSecond: TSource<T>;
      const aComparer: IEqualityComparer<T> = nil): boolean; overload; static;

    /// <summary>
    ///   Determines whether every distinct element of the first source is contained in the second source.
    /// </summary>
    /// <param name="aFirst">The source to test for inclusion.</param>
    /// <param name="aSecond">The source to test against.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    class function IsSubsetOf<T>(
      const aFirst, aSecond: array of T;
      const aComparer: IEqualityComparer<T> = nil): boolean; overload; static;

    /// <summary>Determines whether the first source contains every distinct element of the second source.</summary>
    /// <param name="aFirst">The source to test.</param>
    /// <param name="aSecond">The source whose elements must be contained.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    class function IsSupersetOf<T>(
      const aFirst, aSecond: TSource<T>;
      const aComparer: IEqualityComparer<T> = nil): boolean; overload; static; inline;

    /// <summary>Determines whether the first source contains every distinct element of the second source.</summary>
    /// <param name="aFirst">The source to test.</param>
    /// <param name="aSecond">The source whose elements must be contained.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    class function IsSupersetOf<T>(
      const aFirst, aSecond: array of T;
      const aComparer: IEqualityComparer<T> = nil): boolean; overload; static;

    /// <summary>Generates successive values by repeatedly applying a function to the previous value.</summary>
    /// <param name="aCount">The requested number of elements, must be nonnegative.</param>
    /// <param name="aSeed">The initial value.</param>
    /// <param name="aFunc">Computes the next value from the previous value.</param>
    /// <exception cref="EEnsureError">A required callback is nil. The count is negative.</exception>
    class function Iterate<T>(
      const aCount: integer;
      const aSeed: T;
      const aFunc: TConstFunc<T, T>): TSequence<T>; static;

    /// <summary>
    ///   Correlates elements from two sources by matching keys and projects each matching pair into a result.
    /// </summary>
    /// <param name="aSource">The elements to process.</param>
    /// <param name="aOther">The other collection to process.</param>
    /// <param name="aKeySelector">Selects the key for each element.</param>
    /// <param name="aOtherKeySelector">Selects the key for each element of the other collection.</param>
    /// <param name="aResultSelector">Builds a result from the paired inputs.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    class function Join<T,U,K,R>(
      const aSource: TSource<T>;
      const aOther: TSource<U>;
      const aKeySelector: TConstFunc<T,K>;
      const aOtherKeySelector: TConstFunc<U,K>;
      const aResultSelector: TConstFunc<T,U,R>;
      const aComparer: IEqualityComparer<K> = nil
    ): TSequence<R>; static;

    /// <summary>Returns the last element, or None if the collection is empty.</summary>
    /// <param name="aSource">The source elements.</param>
    class function Last<T>(const aSource: TSource<T>): TOption<T>; overload; static;

    /// <summary>Returns the last matching element, or None if nothing matches.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aPredicate">The condition to evaluate for an element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    class function Last<T>(
      const aSource: TSource<T>;
      const aPredicate: TConstPredicate<T>): TOption<T>; overload; static;

    /// <summary>Returns the last matching element, or None if nothing matches.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aPredicate">The condition to evaluate for an element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    class function Last<T>(
      const aSource: array of T;
      const aPredicate: TConstPredicate<T>): TOption<T>; overload; static;

    /// <summary>Returns the last index of the requested value, or -1 if absent.</summary>
    /// <param name="aSource">The source collection.</param>
    /// <param name="aItem">The value to locate.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    class function LastIndexOf<T>(
      const aSource: TSource<T>;
      const aItem: T;
      const aComparer: IEqualityComparer<T> = nil): integer; overload; static;

    /// <summary>Returns the last index of the requested value, or -1 if absent.</summary>
    /// <param name="aSource">The source open array.</param>
    /// <param name="aItem">The value to locate.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    class function LastIndexOf<T>(
      const aSource: array of T;
      const aItem: T;
      const aComparer: IEqualityComparer<T> = nil): integer; overload; static;

    /// <summary>Finds the last contiguous occurrence of a pattern within a span.</summary>
    /// <param name="aSource">The source collection.</param>
    /// <param name="aPattern">The pattern to find.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    class function LastIndexOfSequence<T>(
      const aSource, aPattern: TSource<T>;
      const aComparer: IEqualityComparer<T> = nil): integer; static;

    /// <summary>
    ///   Performs a left outer equijoin, preserving unmatched first-source elements and the encounter order of
    ///   matching elements.
    /// </summary>
    /// <param name="aSource">The elements to process.</param>
    /// <param name="aOther">The other collection to process.</param>
    /// <param name="aKeySelector">Selects the key for each element.</param>
    /// <param name="aOtherKeySelector">Selects the key for each element of the other collection.</param>
    /// <param name="aResultSelector">Builds a result from the paired inputs.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    class function LeftJoin<T,U,K,R>(
      const aSource: TSource<T>;
      const aOther: TSource<U>;
      const aKeySelector: TConstFunc<T,K>;
      const aOtherKeySelector: TConstFunc<U,K>;
      const aResultSelector: TConstFunc<T,TOption<U>,R>;
      const aComparer: IEqualityComparer<K> = nil): TSequence<R>; static;

    /// <summary>Compares two sources lexicographically.</summary>
    /// <param name="aFirst">The first source.</param>
    /// <param name="aSecond">The second source.</param>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    class function LexicographicalCompare<T>(
      const aFirst, aSecond: TSource<T>;
      const aComparer: IComparer<T> = nil): integer; static;

    /// <summary>Generates evenly spaced values over an inclusive numeric interval.</summary>
    /// <param name="aLow">The inclusive lower bound.</param>
    /// <param name="aHigh">The inclusive upper bound.</param>
    /// <param name="aCount">The requested number of elements, must be nonnegative.</param>
    /// <exception cref="EEnsureError">
    ///   The count is negative. The lower bound exceeds the upper bound. An endpoint is not finite.
    /// </exception>
    class function LinSpace(
      const aLow, aHigh: double;
      const aCount: integer): TNumSequence; overload; static;

    /// <summary>
    ///   Generates evenly spaced values over an inclusive numeric interval. Projects each generated value using
    ///   the supplied function.
    /// </summary>
    /// <param name="aLow">The inclusive lower bound.</param>
    /// <param name="aHigh">The inclusive upper bound.</param>
    /// <param name="aCount">The requested number of elements, must be nonnegative.</param>
    /// <param name="aFunc">Projects each input value to an output value.</param>
    /// <exception cref="EEnsureError">
    ///   A required callback is nil. The count is negative. The lower bound exceeds the upper bound. An endpoint
    ///   is not finite.
    /// </exception>
    class function LinSpace<T>(
      const aLow, aHigh: double;
      const aCount: integer;
      const aFunc: TConstFunc<double, T>): TSequence<T>; overload; static;

    /// <summary>
    ///   Returns the first position at or after the requested value in sorted order, or Count if none exists.
    /// </summary>
    /// <param name="aSource">The sorted source to search.</param>
    /// <param name="aItem">The item for which to locate the lower bound.</param>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    /// <remarks>The source must already be sorted using the same ordering.</remarks>
    class function LowerBound<T>(
      const aSource: TSource<T>;
      const aItem: T;
      const aComparer: IComparer<T> = nil): integer; static;

    /// <summary>
    ///   Returns the first position at or after the requested key in sorted order, or Count if none exists.
    /// </summary>
    /// <param name="aSource">The elements to process.</param>
    /// <param name="aKey">The key to locate.</param>
    /// <param name="aKeySelector">Selects the key for each element.</param>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    /// <remarks>The source must already be sorted using the same ordering.</remarks>
    class function LowerBoundBy<T, K>(
      const aSource: TSource<T>;
      const aKey: K;
      const aKeySelector: TConstFunc<T, K>;
      const aComparer: IComparer<K> = nil): integer; static;

    /// <summary>Applies a function to each element and returns the results in source order.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aFunc">Projects each input value to an output value.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    class function Map<T, R>(const aSource: TSource<T>; const aFunc: TConstFunc<T, R>): TSequence<R>; overload; static;

    /// <summary>Applies a function to each element and returns the results in source order.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aFunc">Projects each input value to an output value.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    class function Map<T, R>(const aSource: array of T; const aFunc: TConstFunc<T, R>): TSequence<R>; overload; static;

    /// <summary>Transforms each element of the slice in place.</summary>
    /// <param name="aSource">The writable source slice.</param>
    /// <param name="aFunc">The element projection.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    class procedure MapIn<T>(const aSource: TSlice<T>; const aFunc: TConstFunc<T,T>); static;

    /// <summary>Returns the largest element by key, or None for an empty source.</summary>
    /// <param name="aSource">The source collection.</param>
    /// <param name="aKeySelector">Selects the key for each element.</param>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    /// <exception cref="EEnsureError">The key selector is nil.</exception>
    class function MaxBy<T, K>(
      const aSource: TSource<T>;
      const aKeySelector: TConstFunc<T, K>;
      const aComparer: IComparer<K> = nil): TOption<T>; static;

    /// <summary>Returns the smallest element by key, or None for an empty source.</summary>
    /// <param name="aSource">The source collection.</param>
    /// <param name="aKeySelector">Selects the key for each element.</param>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    /// <exception cref="EEnsureError">The key selector is nil.</exception>
    class function MinBy<T, K>(
      const aSource: TSource<T>;
      const aKeySelector: TConstFunc<T, K>;
      const aComparer: IComparer<K> = nil): TOption<T>; static;

    /// <summary>Returns the smallest and largest elements by key, or None for an empty source.</summary>
    /// <param name="aSource">The source to examine.</param>
    /// <param name="aKeySelector">Selects the key for each element.</param>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    /// <exception cref="EEnsureError">The key selector is nil.</exception>
    class function MinMaxBy<T, K>(
      const aSource: TSource<T>;
      const aKeySelector: TConstFunc<T, K>;
      const aComparer: IComparer<K> = nil): TOption<TMinMax<T>>; static;

    /// <summary>Returns the smallest and largest elements, or None for an empty source.</summary>
    /// <param name="aSource">The source to examine.</param>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    class function MinMaxValue<T>(
      const aSource: TSource<T>;
      const aComparer: IComparer<T> = nil):
      TOption<TMinMax<T>>; static;

    /// <summary>Returns the smallest element, or None for an empty source.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    class function MinValue<T>(
      const aSource: TSource<T>;
      const aComparer: IComparer<T> = nil):
      TOption<T>; overload; static;

    /// <summary>Returns the smallest element, or None for an empty source.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    class function MinValue<T>(
      const aSource: array of T;
      const aComparer: IComparer<T> = nil):
      TOption<T>; overload; static;

    /// <summary>Returns the largest element, or None for an empty source.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    class function MaxValue<T>(
      const aSource: TSource<T>;
      const aComparer: IComparer<T> = nil):
      TOption<T>; overload; static;

    /// <summary>Returns the largest element, or None for an empty source.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    class function MaxValue<T>(
      const aSource: array of T;
      const aComparer: IComparer<T> = nil):
      TOption<T>; overload; static;

    /// <summary>
    ///   Merges two ordered sources into a single ordered result, preserving all elements from both sources.
    /// </summary>
    /// <param name="aFirst">The first ordered source to merge.</param>
    /// <param name="aSecond">The second ordered source to merge.</param>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    /// <remarks>Both inputs must already be sorted using the same ordering.</remarks>
    class function Merge<T>(
      const aFirst, aSecond: TSource<T>;
      const aComparer: IComparer<T> = nil): TSequence<T>; static;

    /// <summary>Moves an element to another position within a slice in place.</summary>
    /// <param name="aSource">The slice to modify.</param>
    /// <param name="aFromIndex">The relative index of the element to move.</param>
    /// <param name="aToIndex">The relative destination index.</param>
    /// <exception cref="EEnsureError">Either index is outside the bounds of the slice.</exception>
    class procedure MoveIn<T>(const aSource: TSlice<T>; const aFromIndex, aToIndex: integer); static;

    /// <summary>Tests whether no element satisfies a predicate.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aPredicate">The condition to evaluate for an element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    class function None<T>(
      const aSource: TSource<T>;
      const aPredicate: TConstPredicate<T>): boolean; overload; static; inline;

    /// <summary>Tests whether no element satisfies a predicate.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aPredicate">The condition to evaluate for an element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    class function None<T>(const aSource: array of T; const aPredicate: TConstPredicate<T>): boolean; overload; static;

    /// <summary>
    ///   Rearranges the slice into the next lexicographic order, returning False without changes if already last.
    /// </summary>
    /// <param name="aSource">The elements to process.</param>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    class function NextPermutation<T>(const aSource: TSlice<T>; const aComparer: IComparer<T> = nil): boolean; static;

    /// <summary>
    ///   Returns the element at the requested rank in sorted order, or None if the rank is out of range.
    /// </summary>
    /// <param name="aSource">The elements to process.</param>
    /// <param name="aIndex">The zero-based rank in sorted order.</param>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    class function NthElement<T>(
      const aSource: TSource<T>;
      const aIndex: integer;
      const aComparer: IComparer<T> = nil): TOption<T>; static;

    /// <summary>Returns the element at the requested rank by key, or None if the rank is out of range.</summary>
    /// <param name="aSource">The elements to process.</param>
    /// <param name="aIndex">The zero-based rank in sorted order.</param>
    /// <param name="aKeySelector">Selects the key for each element.</param>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    class function NthElementBy<T, K>(
      const aSource: TSource<T>;
      const aIndex: integer;
      const aKeySelector: TConstFunc<T, K>;
      const aComparer: IComparer<K> = nil): TOption<T>; static;

    /// <summary>Returns the objects compatible with the requested class, skipping incompatible objects.</summary>
    /// <param name="aSource">The source collection.</param>
    class function OfType<T: class; R: class>(const aSource: TSource<T>): TSequence<R>; static;

    /// <summary>Determines whether the sources contain at least one common element.</summary>
    /// <param name="aFirst">The first source.</param>
    /// <param name="aSecond">The second source.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    class function Overlaps<T>(
      const aFirst, aSecond: TSource<T>;
      const aComparer: IEqualityComparer<T> = nil): boolean; overload; static;

    /// <summary>Determines whether the sources contain at least one common element.</summary>
    /// <param name="aFirst">The first source.</param>
    /// <param name="aSecond">The second source.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    class function Overlaps<T>(
      const aFirst, aSecond: array of T;
      const aComparer: IEqualityComparer<T> = nil): boolean; overload; static;

    /// <summary>Applies a function to each adjacent pair, starting with the first two elements.</summary>
    /// <param name="aSource">The source collection.</param>
    /// <param name="aFunc">Combines each element with its successor.</param>
    /// <exception cref="EEnsureError">The function is nil.</exception>
    class function Pairwise<T, R>(
      const aSource: TSource<T>;
      const aFunc: TConstFunc<T, T, R>): TSequence<R>; overload; static;

    /// <summary>Applies a function to each adjacent pair, starting with the first two elements.</summary>
    /// <param name="aSource">The source open array.</param>
    /// <param name="aFunc">Combines each element with its successor.</param>
    /// <exception cref="EEnsureError">The function is nil.</exception>
    class function Pairwise<T, R>(
      const aSource: array of T;
      const aFunc: TConstFunc<T, T, R>): TSequence<R>; overload; static;

    /// <summary>Separates matching and nonmatching elements into two sequences in source order.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aPredicate">The condition to evaluate for an element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    class function Partition<T>(
      const aSource: TSource<T>;
      const aPredicate: TConstPredicate<T>): TPartition<T>; overload; static;

    /// <summary>Moves matching elements to the front of the slice and returns their count.</summary>
    /// <param name="aSource">The writable source slice.</param>
    /// <param name="aPredicate">The partitioning predicate.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    class function PartitionIn<T>(const aSource: TSlice<T>; const aPredicate: TConstPredicate<T>): integer; static;

    /// <summary>Returns the first failing index in a partitioned source, or Count if all elements pass.</summary>
    /// <param name="aSource">The partitioned source to search.</param>
    /// <param name="aPredicate">The predicate defining the partition. The predicate must be assigned.</param>
    /// <exception cref="EEnsureError">The predicate is nil.</exception>
    class function PartitionPoint<T>(const aSource: TSource<T>; const aPredicate: TConstPredicate<T>): integer; static;

    /// <summary>
    ///   Rearranges the slice into the previous lexicographic order, returning False without changes if already
    ///   first.
    /// </summary>
    /// <param name="aSource">The elements to process.</param>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    class function PrevPermutation<T>(const aSource: TSlice<T>; const aComparer: IComparer<T> = nil): boolean; static;

    /// <summary>Generates an ascending integer range with an inclusive upper bound.</summary>
    /// <param name="aLow">The inclusive lower bound.</param>
    /// <param name="aHigh">The inclusive upper bound.</param>
    /// <exception cref="EEnsureError">
    ///   The lower bound exceeds the upper bound. The required size exceeds the supported integer range.
    /// </exception>
    class function Range(const aLow, aHigh: integer): TIntSequence; overload; static;

    /// <summary>Generates an ascending integer range with an inclusive upper bound.</summary>
    /// <param name="aLow">The inclusive lower bound.</param>
    /// <param name="aHigh">The inclusive upper bound.</param>
    /// <param name="aStep">The positive increment.</param>
    /// <exception cref="EEnsureError">
    ///   The lower bound exceeds the upper bound. The step is not positive. The required size exceeds the
    ///   supported integer range.
    /// </exception>
    class function Range(const aLow, aHigh, aStep: integer): TIntSequence; overload; static;

    /// <summary>
    ///   Generates an ascending integer range with an inclusive upper bound. Projects each generated value using
    ///   the supplied function.
    /// </summary>
    /// <param name="aLow">The inclusive lower bound.</param>
    /// <param name="aHigh">The inclusive upper bound.</param>
    /// <param name="aFunc">Projects each input value to an output value.</param>
    /// <exception cref="EEnsureError">
    ///   A required callback is nil. The lower bound exceeds the upper bound. The required size exceeds the
    ///   supported integer range.
    /// </exception>
    class function Range<T>(
      const aLow, aHigh: integer;
      const aFunc: TConstFunc<integer, T>): TSequence<T>; overload; static;

    /// <summary>
    ///   Generates an ascending integer range with an inclusive upper bound. Projects each generated value using
    ///   the supplied function.
    /// </summary>
    /// <param name="aLow">The inclusive lower bound.</param>
    /// <param name="aHigh">The inclusive upper bound.</param>
    /// <param name="aStep">The positive increment.</param>
    /// <param name="aFunc">Projects each input value to an output value.</param>
    /// <exception cref="EEnsureError">
    ///   A required callback is nil. The lower bound exceeds the upper bound. The step is not positive. The
    ///   required size exceeds the supported integer range.
    /// </exception>
    class function Range<T>(
      const aLow, aHigh, aStep: integer;
      const aFunc: TConstFunc<integer, T>): TSequence<T>; overload; static;

    /// <summary>Generates random integers within the inclusive range, allowing repeats.</summary>
    /// <param name="aLow">The inclusive lower bound.</param>
    /// <param name="aHigh">The inclusive upper bound.</param>
    /// <param name="aCount">The requested number of elements, must be nonnegative.</param>
    /// <exception cref="EEnsureError">The count is negative. The lower bound exceeds the upper bound.</exception>
    class function Random(const aLow, aHigh, aCount: integer): TIntSequence; overload; static;

    /// <summary>Transforms random integers drawn from the inclusive range.</summary>
    /// <param name="aLow">The inclusive lower bound.</param>
    /// <param name="aHigh">The inclusive upper bound.</param>
    /// <param name="aCount">The requested number of elements, must be nonnegative.</param>
    /// <param name="aFunc">Projects each input value to an output value.</param>
    /// <exception cref="EEnsureError">
    ///   A required callback is nil. The count is negative. The lower bound exceeds the upper bound.
    /// </exception>
    class function Random<T>(
      const aLow, aHigh, aCount: integer;
      const aFunc: TConstFunc<integer, T>): TSequence<T>; overload; static;

    /// <summary>Randomly selects source elements with replacement.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aCount">The requested number of elements, must be nonnegative.</param>
    /// <exception cref="EEnsureError">
    ///   The count is negative. A positive count is requested from an empty source.
    /// </exception>
    class function Random<T>(const aSource: array of T; const aCount: integer): TSequence<T>; overload; static;

    /// <summary>Randomly selects source elements with replacement.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aCount">The requested number of elements, must be nonnegative.</param>
    /// <exception cref="EEnsureError">
    ///   The count is negative. A positive count is requested from an empty source.
    /// </exception>
    class function Random<T>(const aSource: TSource<T>; const aCount: integer): TSequence<T>; overload; static;

    /// <summary>Combines elements from left to right, returning the seed for an empty source.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aSeed">The initial value.</param>
    /// <param name="aFunc">Combines the accumulator and next element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    class function Reduce<T, R>(
      const aSource: TSource<T>;
      const aSeed: R;
      const aFunc: TConstFunc<R, T, R>):
      R; overload; static;

    /// <summary>Combines elements from left to right, returning the seed for an empty source.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aSeed">The initial value.</param>
    /// <param name="aFunc">Combines the accumulator and next element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    class function Reduce<T, R>(
      const aSource: array of T;
      const aSeed: R;
      const aFunc: TConstFunc<R, T, R>):
      R; overload; static;

    /// <summary>Combines elements from left to right, returning None for an empty source.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aFunc">Combines the accumulator and next element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    class function Reduce<T>(
      const aSource: TSource<T>;
      const aFunc: TConstFunc<T, T, T>):
      TOption<T>; overload; static;

    /// <summary>Combines elements from left to right, returning None for an empty source.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aFunc">Combines the accumulator and next element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    class function Reduce<T>(
      const aSource: array of T;
      const aFunc: TConstFunc<T, T, T>):
      TOption<T>; overload; static;

    /// <summary>Returns the elements that fail the test, preserving their original order.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aPredicate">The condition to evaluate for an element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    class function Reject<T>(
      const aSource: TSource<T>;
      const aPredicate: TConstPredicate<T>): TSequence<T>; overload; static;

    /// <summary>Returns the elements that fail the test, preserving their original order.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aPredicate">The condition to evaluate for an element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    class function Reject<T>(
      const aSource: array of T;
      const aPredicate: TConstPredicate<T>): TSequence<T>; overload; static;

    /// <summary>Returns a copy with every occurrence of the specified value replaced.</summary>
    /// <param name="aSource">The source collection.</param>
    /// <param name="aOldValue">The value to be replaced.</param>
    /// <param name="aNewValue">The replacement value.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    class function Replace<T>(
      const aSource: TSource<T>;
      const aOldValue, aNewValue: T;
      const aComparer: IEqualityComparer<T> = nil): TSequence<T>; static;

    /// <summary>Returns a copy with each matching element replaced.</summary>
    /// <param name="aSource">The source collection.</param>
    /// <param name="aPredicate">A predicate identifying the elements to be replaced.</param>
    /// <param name="aValue">The replacement value.</param>
    /// <exception cref="EEnsureError">The predicate is not assigned.</exception>
    class function ReplaceIf<T>(
      const aSource: TSource<T>;
      const aPredicate: TConstPredicate<T>;
      const aValue: T): TSequence<T>; static;

    /// <summary>Replaces all elements satisfying the predicate.</summary>
    /// <param name="aSource">The writable source slice.</param>
    /// <param name="aPredicate">The element predicate.</param>
    /// <param name="aValue">The replacement value.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    class procedure ReplaceIfIn<T>(const aSource: TSlice<T>; const aPredicate: TConstPredicate<T>; const aValue: T); static;

    /// <summary>Replaces all occurrences of a value within the slice.</summary>
    /// <param name="aSource">The writable source slice.</param>
    /// <param name="aOldValue">The value to replace.</param>
    /// <param name="aNewValue">The replacement value.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    class procedure ReplaceIn<T>(
      const aSource: TSlice<T>;
      const aOldValue, aNewValue: T;
      const aComparer: IEqualityComparer<T> = nil); static;

    /// <summary>Returns a copy of the elements in reverse order.</summary>
    /// <param name="aSource">The source elements.</param>
    class function Reverse<T>(const aSource: TSource<T>): TSequence<T>; overload; static;

    /// <summary>Invokes an action for each element in reverse order.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aAction">The action to invoke for each element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    class procedure ReverseForEach<T>(const aSource: TSource<T>; const aAction: TConstProc<T>); overload; static;

    /// <summary>Reverses the elements of a slice in place.</summary>
    /// <param name="aSource">The mutable slice whose underlying elements are modified.</param>
    class procedure ReverseIn<T>(const aSource: TSlice<T>); static;

    /// <summary>
    ///   Performs a right outer equijoin, preserving unmatched second-source elements and matching element order.
    /// </summary>
    /// <param name="aSource">The elements to process.</param>
    /// <param name="aOther">The other collection to process.</param>
    /// <param name="aKeySelector">Selects the key for each element.</param>
    /// <param name="aOtherKeySelector">Selects the key for each element of the other collection.</param>
    /// <param name="aResultSelector">Builds a result from the paired inputs.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    class function RightJoin<T,U,K,R>(
      const aSource: TSource<T>;
      const aOther: TSource<U>;
      const aKeySelector: TConstFunc<T,K>;
      const aOtherKeySelector: TConstFunc<U,K>;
      const aResultSelector: TConstFunc<TOption<T>,U,R>;
      const aComparer: IEqualityComparer<K> = nil): TSequence<R>; static;

    /// <summary>Returns a copy rotated left for a positive offset or right for a negative offset.</summary>
    /// <param name="aSource">The source collection.</param>
    /// <param name="aOffset">
    ///   The rotation offset. Positive values rotate towards the beginning of the span, negative values rotate
    ///   towards the end.
    /// </param>
    class function Rotate<T>(const aSource: TSource<T>; const aOffset: integer): TSequence<T>; overload; static;

    /// <summary>Rotates the slice in place, left for a positive offset or right for a negative offset.</summary>
    /// <param name="aSource">The slice whose elements are rotated.</param>
    /// <param name="aOffset">
    ///   The rotation offset. Positive values rotate towards the beginning of the slice, negative values rotate
    ///   towards the end.
    /// </param>
    class procedure RotateIn<T>(const aSource: TSlice<T>; const aOffset: integer); static;

    /// <summary>Selects random positions without replacement, so no source position is used twice.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aCount">
    ///   The requested number of elements, must be nonnegative. Must not exceed the source length.
    /// </param>
    /// <exception cref="EEnsureError">The requested count is negative or exceeds the number of elements.</exception>
    class function Sample<T>(const aSource: TSource<T>; const aCount: integer): TSequence<T>; overload; static;

    /// <summary>Selects random positions without replacement, so no source position is used twice.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aCount">
    ///   The requested number of elements, must be nonnegative. Must not exceed the source length.
    /// </param>
    /// <exception cref="EEnsureError">The requested count is negative or exceeds the number of elements.</exception>
    class function Sample<T>(const aSource: array of T; const aCount: integer): TSequence<T>; overload; static;

    /// <summary>Returns the seed followed by each successive accumulated value.</summary>
    /// <param name="aSource">The source collection.</param>
    /// <param name="aSeed">The initial accumulator value.</param>
    /// <param name="aFunc">Combines the current accumulator with the next element.</param>
    /// <exception cref="EEnsureError">The function is nil or the result count exceeds MaxInt.</exception>
    class function Scan<T, R>(
      const aSource: TSource<T>;
      const aSeed: R;
      const aFunc: TConstFunc<R, T, R>): TSequence<R>; overload; static;

    /// <summary>Returns the seed followed by each successive accumulated value.</summary>
    /// <param name="aSource">The source open array.</param>
    /// <param name="aSeed">The initial accumulator value.</param>
    /// <param name="aFunc">Combines the current accumulator with the next element.</param>
    /// <exception cref="EEnsureError">The function is nil or the result count exceeds MaxInt.</exception>
    class function Scan<T, R>(
      const aSource: array of T;
      const aSeed: R;
      const aFunc: TConstFunc<R, T, R>): TSequence<R>; overload; static;

    /// <summary>Returns each successive accumulated value, starting with the first element.</summary>
    /// <param name="aSource">The source collection.</param>
    /// <param name="aFunc">Combines the current accumulator with the next element.</param>
    /// <exception cref="EEnsureError">The function is nil.</exception>
    class function Scan<T>(
      const aSource: TSource<T>;
      const aFunc: TConstFunc<T, T, T>): TSequence<T>; overload; static;

    /// <summary>Returns each successive accumulated value, starting with the first element.</summary>
    /// <param name="aSource">The source open array.</param>
    /// <param name="aFunc">Combines the current accumulator with the next element.</param>
    /// <exception cref="EEnsureError">The function is nil.</exception>
    class function Scan<T>(
      const aSource: array of T;
      const aFunc: TConstFunc<T, T, T>): TSequence<T>; overload; static;

    /// <summary>Returns the elements that pass the test, preserving their original order.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aPredicate">The condition to evaluate for an element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    class function Select<T>(
      const aSource: TSource<T>;
      const aPredicate: TConstPredicate<T>): TSequence<T>; overload; static;

    /// <summary>Returns the elements that pass the test, preserving their original order.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aPredicate">The condition to evaluate for an element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    class function Select<T>(
      const aSource: array of T;
      const aPredicate: TConstPredicate<T>): TSequence<T>; overload; static;

    /// <summary>
    ///   Returns first-source elements whose keys occur in the second source, preserving encounter order and
    ///   multiplicity.
    /// </summary>
    /// <param name="aSource">The elements to process.</param>
    /// <param name="aOther">The other collection to process.</param>
    /// <param name="aKeySelector">Selects the key for each element.</param>
    /// <param name="aOtherKeySelector">Selects the key for each element of the other collection.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    class function SemiJoin<T,U,K>(
      const aSource: TSource<T>;
      const aOther: TSource<U>;
      const aKeySelector: TConstFunc<T,K>;
      const aOtherKeySelector: TConstFunc<U,K>;
      const aComparer: IEqualityComparer<K> = nil): TSequence<T>; static;

    /// <summary>Copies the requested range of elements into a new sequence.</summary>
    /// <param name="aSource">The source collection.</param>
    /// <param name="aStartIndex">The zero-based start position. Negative positions count back from the end.</param>
    /// <param name="aLength">The maximum number of elements to include. A nonpositive length selects none.</param>
    class function Sequence<T>(
      const aSource: TSource<T>;
      const aStartIndex: integer = 0;
      const aLength: integer = MaxInt): TSequence<T>; overload; static;

    /// <summary>Copies the elements at the requested positions in the order given.</summary>
    /// <param name="aSource">The source collection.</param>
    /// <param name="aIndices">The zero-based indices relative to the source span.</param>
    /// <exception cref="EEnsureError">An index is outside the source.</exception>
    class function Sequence<T>(
      const aSource: TSource<T>;
      const aIndices: array of integer): TSequence<T>; overload; static;

    /// <summary>Determines whether two sequences contain equal elements in the same order.</summary>
    /// <param name="aFirst">The first source span.</param>
    /// <param name="aSecond">The second source span.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    class function SequenceEqual<T>(
      const aFirst, aSecond: TSource<T>;
      const aComparer: IEqualityComparer<T> = nil): boolean; overload; static;

    /// <summary>Determines whether two sequences contain equal elements in the same order.</summary>
    /// <param name="aFirst">The first source open array.</param>
    /// <param name="aSecond">The second source open array.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    class function SequenceEqual<T>(
      const aFirst, aSecond: array of T;
      const aComparer: IEqualityComparer<T> = nil): boolean; overload; static;

    /// <summary>Shifts the elements of a slice to the left in place.</summary>
    /// <param name="aSource">The slice to modify.</param>
    /// <param name="aOffset">The number of positions to shift.</param>
    /// <param name="aValue">The value assigned to vacated positions.</param>
    /// <exception cref="EEnsureError">The offset is negative.</exception>
    class procedure ShiftLeftIn<T>(const aSource: TSlice<T>; const aOffset: integer; const aValue: T); static;

    /// <summary>Shifts the elements of a slice to the right in place.</summary>
    /// <param name="aSource">The slice to modify.</param>
    /// <param name="aOffset">The number of positions to shift.</param>
    /// <param name="aValue">The value assigned to vacated positions.</param>
    /// <exception cref="EEnsureError">The offset is negative.</exception>
    class procedure ShiftRightIn<T>(const aSource: TSlice<T>; const aOffset: integer; const aValue: T); static;

    /// <summary>Returns the only element, or None if the collection does not contain exactly one element.</summary>
    /// <param name="aSource">The source collection.</param>
    class function Single<T>(const aSource: TSource<T>): TOption<T>; overload; static;

    /// <summary>Returns the only matching element, or None if zero or multiple elements match.</summary>
    /// <param name="aSource">The source collection.</param>
    /// <param name="aPredicate">The selection predicate.</param>
    /// <exception cref="EEnsureError">The predicate is nil.</exception>
    class function Single<T>(
      const aSource: TSource<T>;
      const aPredicate: TConstPredicate<T>): TOption<T>; overload; static;

    /// <summary>Returns the only matching element, or None if zero or multiple elements match.</summary>
    /// <param name="aSource">The source open array.</param>
    /// <param name="aPredicate">The selection predicate.</param>
    /// <exception cref="EEnsureError">The predicate is nil.</exception>
    class function Single<T>(
      const aSource: array of T;
      const aPredicate: TConstPredicate<T>): TOption<T>; overload; static;

    /// <summary>Randomly permutes the elements of a source.</summary>
    /// <param name="aSource">The source elements.</param>
    class function Shuffle<T>(const aSource: TSource<T>): TSequence<T>; overload; static;

    /// <summary>Randomly permutes the elements of a source.</summary>
    /// <param name="aSource">The source elements.</param>
    class function Shuffle<T>(const aSource: array of T): TSequence<T>; overload; static;

    /// <summary>Randomly permutes the elements of a slice in place.</summary>
    /// <param name="aSource">The mutable slice whose underlying elements are modified.</param>
    class procedure ShuffleIn<T>(const aSource: TSlice<T>); static;

    /// <summary>Discards a specified number of leading elements.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aCount">The requested number of elements, must be nonnegative.</param>
    /// <exception cref="EEnsureError">The count is negative.</exception>
    class function Skip<T>(const aSource: TSource<T>; const aCount: integer): TSequence<T>; overload; static;

    /// <summary>Discards a specified number of trailing elements.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aCount">The requested number of elements, must be nonnegative.</param>
    /// <exception cref="EEnsureError">The count is negative.</exception>
    class function SkipLast<T>(const aSource: TSource<T>; const aCount: integer): TSequence<T>; overload; static;

    /// <summary>Returns the elements starting with the first one that passes the test.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aPredicate">The condition to evaluate for an element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    class function SkipUntil<T>(
      const aSource: TSource<T>;
      const aPredicate: TConstPredicate<T>): TSequence<T>; overload; static;

    /// <summary>Returns the elements starting with the first one that passes the test.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aPredicate">The condition to evaluate for an element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    class function SkipUntil<T>(
      const aSource: array of T;
      const aPredicate: TConstPredicate<T>): TSequence<T>; overload; static;

    /// <summary>Discards leading elements while a predicate succeeds.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aPredicate">The condition to evaluate for an element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    class function SkipWhile<T>(
      const aSource: TSource<T>;
      const aPredicate: TConstPredicate<T>): TSequence<T>; overload; static;

    /// <summary>Discards leading elements while a predicate succeeds.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aPredicate">The condition to evaluate for an element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    class function SkipWhile<T>(
      const aSource: array of T;
      const aPredicate: TConstPredicate<T>): TSequence<T>; overload; static;

    /// <summary>
    ///   Creates a mutable view over a consecutive range of source elements without copying the underlying
    ///   elements.
    /// </summary>
    /// <param name="aSource">The source slice.</param>
    /// <param name="aStartIndex">The zero-based start position. Negative positions count back from the end.</param>
    /// <param name="aLength">The maximum number of elements to include. A nonpositive length selects none.</param>
    class function Slice<T>(
      const aSource: TSlice<T>;
      const aStartIndex: integer;
      const aLength: integer = MaxInt): TSlice<T>; static;

    /// <summary>Returns a read-only view of a region within a span.</summary>
    /// <param name="aSource">The source collection.</param>
    /// <param name="aStartIndex">The zero-based start position. Negative positions count back from the end.</param>
    /// <param name="aLength">The maximum number of elements to include. A nonpositive length selects none.</param>
    class function Span<T>(
      const aSource: TSource<T>;
      const aStartIndex: integer;
      const aLength: integer = MaxInt): TSpan<T>; static;

    /// <summary>Splits the source before the requested index, or at the end if the index exceeds the count.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aIndex">The number of elements to place in the left sequence, limited to the source count.</param>
    /// <exception cref="EEnsureError">The index is negative.</exception>
    class function SplitAt<T>(const aSource: TSource<T>; const aIndex: integer): TSplit<T>; overload; static;

    /// <summary>
    ///   Splits a source into contiguous spans whenever a specified relationship between consecutive elements
    ///   holds.
    /// </summary>
    /// <param name="aSource">The source span.</param>
    /// <param name="aPredicate">
    ///   A binary predicate receiving the previous element followed by the current element. Returning True
    ///   establishes a new span beginning at the current element.
    /// </param>
    /// <exception cref="EEnsureError">The predicate is not assigned.</exception>
    class function SplitWhen<T>(
      const aSource: TSpan<T>;
      const aPredicate: TConstPredicate<T,T>):
      TSequence<TSpan<T>>; static;

    /// <summary>Returns a sorted copy of the elements using the requested ordering.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    class function Sort<T>(
      const aSource: TSource<T>;
      const aComparer: IComparer<T> = nil): TSequence<T>; overload; static;

    /// <summary>Returns a sorted copy of the elements using the requested ordering.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    class function Sort<T>(
      const aSource: array of T;
      const aComparer: IComparer<T> = nil): TSequence<T>; overload; static;

    /// <summary>Returns a copy sorted by the key selected for each element.</summary>
    /// <param name="aSource">The source collection.</param>
    /// <param name="aKeySelector">Selects the key for each element.</param>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    /// <exception cref="EEnsureError">The key selector is not assigned.</exception>
    class function SortBy<T,K>(
      const aSource: TSource<T>;
      const aKeySelector: TConstFunc<T,K>;
      const aComparer: IComparer<K> = nil): TSequence<T>; static;

    /// <summary>Sorts a slice in place according to a projected key.</summary>
    /// <param name="aSource">The slice to modify.</param>
    /// <param name="aKeySelector">Selects the key for each element.</param>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    /// <exception cref="EEnsureError">The key selector is nil.</exception>
    class procedure SortByIn<T, K>(
      const aSource: TSlice<T>;
      const aKeySelector: TConstFunc<T, K>;
      const aComparer: IComparer<K> = nil); static;

    /// <summary>Sorts a slice in place according to an ordering comparer.</summary>
    /// <param name="aSource">The mutable slice whose underlying elements are modified.</param>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    class procedure SortIn<T>(const aSource: TSlice<T>; const aComparer: IComparer<T> = nil); static;

    /// <summary>Returns a sorted copy that preserves the relative order of equal elements.</summary>
    /// <param name="aSource">The elements to process.</param>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    class function StableSort<T>(const aSource: TSource<T>; const aComparer: IComparer<T> = nil): TSequence<T>; static;

    /// <summary>Determines whether a sequence begins with a specified pattern.</summary>
    /// <param name="aSource">The source collection.</param>
    /// <param name="aPattern">The prefix to match.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    class function StartsWith<T>(
      const aSource, aPattern: TSpan<T>;
      const aComparer: IEqualityComparer<T> = nil): boolean; static;

    /// <summary>Adds the elements of the source.</summary>
    /// <param name="aSource">The source elements.</param>
    class function Sum(const aSource: TSource<integer>): Int64; overload; static;

    /// <summary>Adds the elements of the source.</summary>
    /// <param name="aSource">The source elements.</param>
    class function Sum(const aSource: array of integer): Int64; overload; static;

    /// <summary>Adds the elements of the source.</summary>
    /// <param name="aSource">The source elements.</param>
    class function Sum(const aSource: TSource<double>): double; overload; static;

    /// <summary>Adds the elements of the source.</summary>
    /// <param name="aSource">The source elements.</param>
    class function Sum(const aSource: array of double): double; overload; static;

    /// <summary>Exchanges two elements within the slice.</summary>
    /// <param name="aSource">The writable source slice.</param>
    /// <param name="aFirst">The first relative index.</param>
    /// <param name="aSecond">The second relative index.</param>
    /// <exception cref="EEnsureError">Either index is outside the slice bounds.</exception>
    class procedure SwapIn<T>(const aSource: TSlice<T>; const aFirst, aSecond: integer); static;

    /// <summary>Exchanges two equally sized regions within a slice in place.</summary>
    /// <param name="aSource">The slice to modify.</param>
    /// <param name="aFirstIndex">The relative start of the first region.</param>
    /// <param name="aSecondIndex">The relative start of the second region.</param>
    /// <param name="aLength">The number of elements in each region.</param>
    /// <exception cref="EEnsureError">
    ///   The length is negative, either region is outside the bounds of the slice, or distinct regions overlap.
    /// </exception>
    class procedure SwapRangesIn<T>(
      const aSource: TSlice<T>;
      const aFirstIndex, aSecondIndex, aLength: integer); static;

    /// <summary>Computes the distinct elements present in exactly one source.</summary>
    /// <param name="aFirst">The first source.</param>
    /// <param name="aSecond">The second source.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    /// <exception cref="EEnsureError">The required size exceeds the supported integer range.</exception>
    class function SymmetricDifference<T>(
      const aFirst, aSecond: TSource<T>;
      const aComparer: IEqualityComparer<T> = nil):
      TSequence<T>; overload; static;

    /// <summary>Computes the distinct elements present in exactly one source.</summary>
    /// <param name="aFirst">The first source.</param>
    /// <param name="aSecond">The second source.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    /// <exception cref="EEnsureError">The required size exceeds the supported integer range.</exception>
    class function SymmetricDifference<T>(
      const aFirst: TSource<T>;
      const aSecond: array of T;
      const aComparer: IEqualityComparer<T> = nil):
      TSequence<T>; overload; static;

    /// <summary>Computes the distinct elements present in exactly one source.</summary>
    /// <param name="aFirst">The first source.</param>
    /// <param name="aSecond">The second source.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    /// <exception cref="EEnsureError">The required size exceeds the supported integer range.</exception>
    class function SymmetricDifference<T>(
      const aFirst: array of T;
      const aSecond: TSource<T>;
      const aComparer: IEqualityComparer<T> = nil):
      TSequence<T>; overload; static;

    /// <summary>Returns the symmetric difference of two sources by projected key.</summary>
    /// <param name="aFirst">The first input collection.</param>
    /// <param name="aSecond">The second input collection.</param>
    /// <param name="aKeySelector">Selects the key for each element.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    class function SymmetricDifferenceBy<T, K>(
      const aFirst, aSecond: TSource<T>;
      const aKeySelector: TConstFunc<T, K>;
      const aComparer: IEqualityComparer<K> = nil): TSequence<T>; static;

    /// <summary>Retains a specified number of leading elements.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aCount">The requested number of elements, must be nonnegative.</param>
    /// <exception cref="EEnsureError">The count is negative.</exception>
    class function Take<T>(const aSource: TSource<T>; const aCount: integer): TSequence<T>; overload; static;

    /// <summary>Retains a specified number of trailing elements.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aCount">The requested number of elements, must be nonnegative.</param>
    /// <exception cref="EEnsureError">The count is negative.</exception>
    class function TakeLast<T>(const aSource: TSource<T>; const aCount: integer): TSequence<T>; overload; static;

    /// <summary>Returns the elements before the first one that passes the test.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aPredicate">The condition to evaluate for an element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    class function TakeUntil<T>(
      const aSource: TSource<T>;
      const aPredicate: TConstPredicate<T>): TSequence<T>; overload; static;

    /// <summary>Returns the elements before the first one that passes the test.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aPredicate">The condition to evaluate for an element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    class function TakeUntil<T>(
      const aSource: array of T;
      const aPredicate: TConstPredicate<T>): TSequence<T>; overload; static;

    /// <summary>Retains leading elements while a predicate succeeds.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aPredicate">The condition to evaluate for an element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    class function TakeWhile<T>(
      const aSource: TSource<T>;
      const aPredicate: TConstPredicate<T>): TSequence<T>; overload; static;

    /// <summary>Retains leading elements while a predicate succeeds.</summary>
    /// <param name="aSource">The source elements.</param>
    /// <param name="aPredicate">The condition to evaluate for an element.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    class function TakeWhile<T>(
      const aSource: array of T;
      const aPredicate: TConstPredicate<T>): TSequence<T>; overload; static;

    /// <summary>Returns a sequence containing the requested number of copies of a value.</summary>
    /// <param name="aCount">The requested number of elements, must be nonnegative.</param>
    /// <param name="aValue">The value to repeat.</param>
    /// <exception cref="EEnsureError">The count is negative.</exception>
    class function Times<T>(const aCount: integer; const aValue: T): TSequence<T>; overload; static;

    /// <summary>Generates values by invoking a function once per element with its zero-based index.</summary>
    /// <param name="aCount">The requested number of elements, must be nonnegative.</param>
    /// <param name="aFunc">Produces a value for each output position.</param>
    /// <exception cref="EEnsureError">A required callback is nil. The count is negative.</exception>
    class function Times<T>(const aCount: integer; const aFunc: TConstFunc<integer, T>): TSequence<T>; overload; static;

    /// <summary>Generates values by invoking a function once per element.</summary>
    /// <param name="aCount">The requested number of elements, must be nonnegative.</param>
    /// <param name="aFunc">Produces a value for each output position.</param>
    /// <exception cref="EEnsureError">A required callback is nil. The count is negative.</exception>
    class function Times<T>(const aCount: integer; const aFunc: TConstFunc<T>): TSequence<T>; overload; static;

    /// <summary>Returns the specified number of greatest elements, ordered from greatest to least.</summary>
    /// <param name="aSource">The source to examine.</param>
    /// <param name="aCount">The maximum number of elements to return. Must be nonnegative.</param>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    /// <exception cref="EEnsureError">The requested count is negative.</exception>
    class function TopN<T>(
      const aSource: TSource<T>;
      const aCount: integer;
      const aComparer: IComparer<T> = nil): TSequence<T>; static;

    /// <summary>
    ///   Selects the specified number of elements having the greatest projected keys according to the supplied
    ///   comparer.
    /// </summary>
    /// <param name="aSource">The source of elements to select from.</param>
    /// <param name="aCount">The maximum number of elements to select.</param>
    /// <param name="aKeySelector">Selects the key for each element.</param>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    /// <exception cref="EEnsureError">The count is negative or the key selector is nil.</exception>
    class function TopNBy<T, K>(
      const aSource: TSource<T>;
      const aCount: integer;
      const aKeySelector: TConstFunc<T, K>;
      const aComparer: IComparer<K> = nil): TSequence<T>; static;

    /// <summary>
    ///   Generates a sequence from an initial state until the generator indicates that generation is complete.
    /// </summary>
    /// <param name="aSeed">The initial generator state.</param>
    /// <param name="aFunc">The state-driven generator.</param>
    /// <exception cref="EEnsureError">The function is nil or the result count would exceed MaxInt.</exception>
    class function Unfold<S, T>(const aSeed: S; const aFunc: TUnfoldFunc<S, T>): TSequence<T>; static;

    /// <summary>Computes the distinct elements present in either source.</summary>
    /// <param name="aFirst">The first source.</param>
    /// <param name="aSecond">The second source.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    /// <exception cref="EEnsureError">The required size exceeds the supported integer range.</exception>
    class function Union<T>(
      const aFirst, aSecond: TSource<T>;
      const aComparer: IEqualityComparer<T> = nil):
      TSequence<T>; overload; static;

    /// <summary>Computes the distinct elements present in either source.</summary>
    /// <param name="aFirst">The first source.</param>
    /// <param name="aSecond">The second source.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    /// <exception cref="EEnsureError">The required size exceeds the supported integer range.</exception>
    class function Union<T>(
      const aFirst: TSource<T>;
      const aSecond: array of T;
      const aComparer: IEqualityComparer<T> = nil):
      TSequence<T>; overload; static;

    /// <summary>Computes the distinct elements present in either source.</summary>
    /// <param name="aFirst">The first source.</param>
    /// <param name="aSecond">The second source.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    /// <exception cref="EEnsureError">The required size exceeds the supported integer range.</exception>
    class function Union<T>(
      const aFirst: array of T;
      const aSecond: TSource<T>;
      const aComparer: IEqualityComparer<T> = nil):
      TSequence<T>; overload; static;

    /// <summary>Returns the union of two sources by projected key.</summary>
    /// <param name="aFirst">The first input collection.</param>
    /// <param name="aSecond">The second input collection.</param>
    /// <param name="aKeySelector">Selects the key for each element.</param>
    /// <param name="aComparer">The equality comparer, or nil for the default.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    class function UnionBy<T, K>(
      const aFirst, aSecond: TSource<T>;
      const aKeySelector: TConstFunc<T, K>;
      const aComparer: IEqualityComparer<K> = nil): TSequence<T>; static;

    /// <summary>Separates a source of pairs into two corresponding sequences.</summary>
    /// <param name="aSource">The source of pairs.</param>
    class function Unzip<T,U>(
      const aSource: TSource<TPair<T,U>>):
      TUnzip<T,U>; static;

    /// <summary>
    ///   Returns the first position after the requested value in sorted order, or Count if none exists.
    /// </summary>
    /// <param name="aSource">The sorted source to search.</param>
    /// <param name="aItem">The item for which to locate the upper bound.</param>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    /// <remarks>The source must already be sorted using the same ordering.</remarks>
    class function UpperBound<T>(
      const aSource: TSource<T>;
      const aItem: T;
      const aComparer: IComparer<T> = nil): integer; static;

    /// <summary>Returns the first position after the requested key in sorted order, or Count if none exists.</summary>
    /// <param name="aSource">The elements to process.</param>
    /// <param name="aKey">The key to locate.</param>
    /// <param name="aKeySelector">Selects the key for each element.</param>
    /// <param name="aComparer">The ordering comparer, or nil for the default.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    /// <remarks>The source must already be sorted using the same ordering.</remarks>
    class function UpperBoundBy<T, K>(
      const aSource: TSource<T>;
      const aKey: K;
      const aKeySelector: TConstFunc<T, K>;
      const aComparer: IComparer<K> = nil): integer; static;

    /// <summary>Returns read-only windows over the source, advancing by the requested step.</summary>
    /// <param name="aSource">The source span.</param>
    /// <param name="aSize">The maximum number of elements in each window. Must be positive.</param>
    /// <param name="aStep">
    ///   The distance between successive window starting indices. Must be positive. Defaults to one.
    /// </param>
    /// <param name="aPartial">
    ///   Whether to include partial windows containing fewer than aSize elements. Defaults to False.
    /// </param>
    /// <exception cref="EEnsureError">The window size or step is not positive.</exception>
    class function Window<T>(
      const aSource: TSpan<T>;
      const aSize: integer;
      const aStep: integer = 1;
      const aPartial: boolean = False): TSequence<TSpan<T>>; static;

    /// <summary>Combines corresponding elements in order, stopping when the shorter input ends.</summary>
    /// <param name="aFirst">The first source.</param>
    /// <param name="aSecond">The second source.</param>
    /// <param name="aFunc">Combines elements at the same position in each source.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    class function Zip<T, U, R>(
      const aFirst: TSource<T>;
      const aSecond: TSource<U>;
      const aFunc: TConstFunc<T, U, R>): TSequence<R>; overload; static;

    /// <summary>Combines corresponding elements in order, stopping when the shorter input ends.</summary>
    /// <param name="aFirst">The first source.</param>
    /// <param name="aSecond">The second source.</param>
    /// <param name="aFunc">Combines elements at the same position in each source.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    class function Zip<T, U, R>(
      const aFirst: array of T;
      const aSecond: array of U;
      const aFunc: TConstFunc<T, U, R>): TSequence<R>; overload; static;
  end;

  {$endregion}

  /// <summary>Returns the shared adapter for converting strings and collection views.</summary>
  /// <remarks>Do not free the shared adapter.</remarks>
  function Adapt: TCxAdapter;

implementation

uses
  System.Math;

{ functions }

{----------------------------------------------------------------------------------------------------------------------}
function Adapt: TCxAdapter;
begin
  Result := TCxAdapter.fInstance;
end;

{ TIndex }

{----------------------------------------------------------------------------------------------------------------------}
function TIndex<T>.GetIsEmpty: Boolean;
begin
  Result := fCount = 0;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TIndex<T>.GetHasItems: Boolean;
begin
  Result := fCount > 0;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TIndex<T>.GetEnumerator: TViewEnumerator<T>;
begin
  Result := TViewEnumerator<T>.Create(fSource, fList, fArray, fSourceLow, fSourceLow + Pred(fCount));
end;

{----------------------------------------------------------------------------------------------------------------------}
function TIndex<T>.ToArray: TArray<T>;
begin
  SetLength(Result,fCount);

  for var i := Low to High do
    Result[i] := GetItem(i);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TIndex<T>.ToList: TList<T>;
begin
  Result := TList<T>.Create;
  try
    Result.Capacity := fCount;

   for var i := Low to High do
      Result.Add(GetItem(i));
  except
    Result.Free;
    raise;
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TIndex<T>.Implicit(const aSource: TArray<T>): TIndex<T>;
begin
  Result := TIndex<T>.From(aSource,0,Length(aSource));
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TIndex<T>.Implicit(const aSource: TList<T>): TIndex<T>;
begin
  var count := 0;

  if Assigned(aSource) then
    count := aSource.Count;

  Result := TIndex<T>.From(aSource, 0, count);
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TIndex<T>.Implicit(const aSource: array of T): TIndex<T>;
begin
  var len := Length(aSource);

  var items: TArray<T>;
  SetLength(items, len);

  for var i := 0 to Pred(len) do
    items[i] := aSource[i];

  Result := TIndex<T>.From(items,0, len);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TIndex<T>.From(const aSource: TArray<T>; const aSourceLow, aCount: integer): TIndex<T>;
begin
  var sourceCount := Length(aSource);

  Ensure.IsTrue((aSourceLow >= 0) and (aSourceLow <= sourceCount) and (aCount >= 0), 'Invalid index range')
        .IsTrue(aCount <= sourceCount - aSourceLow, 'Invalid index range');

  Result.fSource := idxArray;
  Result.fArray := aSource;
  Result.fList := nil;
  Result.fSourceLow := aSourceLow;
  Result.fCount := aCount;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TIndex<T>.From(const aSource: TList<T>;
  const aSourceLow, aCount: integer): TIndex<T>;
begin
  var sourceCount := 0;

  if Assigned(aSource) then
    sourceCount := aSource.Count;

  Ensure.IsTrue((aSourceLow >= 0) and (aSourceLow <= sourceCount) and (aCount >= 0), 'Invalid index range')
        .IsTrue(aCount <= sourceCount - aSourceLow, 'Invalid index range');

  Result.fSource := idxList;
  Result.fArray := nil;
  Result.fList := aSource;
  Result.fSourceLow := aSourceLow;
  Result.fCount := aCount;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TIndex<T>.GetLow: integer;
begin
  Result := 0;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TIndex<T>.GetHigh: integer;
begin
  Result := Pred(fCount);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TIndex<T>.GetItem(const aIndex: integer): T;
begin
  Ensure.IsTrue((aIndex >= 0) and (aIndex < fCount), 'Index out of range');

  var index := fSourceLow + aIndex;

  case fSource of
    idxArray: Result := fArray[index]
  else
    Result := fList[index];
  end;
end;

{ TSequenceEnumerator<T> }

{----------------------------------------------------------------------------------------------------------------------}
constructor TSequenceEnumerator<T>.Create(const aSource: TArray<T>);
begin
  fSource := aSource;
  fPos    := -1;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequenceEnumerator<T>.DoGetCurrent: T;
begin
  Result := fSource[fPos];
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequenceEnumerator<T>.DoMoveNext: Boolean;
begin
  Inc(fPos);
  Result := fPos < Length(fSource);
end;

{ TSequence<T> }

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.GetCount: integer;
begin
  Result := Length(fItems);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.GetFirst: T;
begin
  Result := GetItem(0);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.GetLast: T;
begin
  Result := GetItem(Pred(Count));
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.GetIsEmpty: Boolean;
begin
  Result := Count = 0;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.GetHasItems: boolean;
begin
  Result := Count > 0;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.GetItem(const aIndex: Integer): T;
begin
  Ensure.IsTrue((aIndex >= 0) and (aIndex < Count), 'Index out of range');

  Result := fItems[aIndex];
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.GetLow: integer;
begin
  Result := 0;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.GetHigh: integer;
begin
  Result := Pred(Count);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.ItemAt(const aIndex: Integer): TOption<T>;
begin
 if (aIndex >= 0) and (aIndex < Count) then
    Result := fItems[aIndex]
  else
    Result.SetNone;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TSequence<T>.Use(const aItems: TArray<T>);
begin
  fItems := aItems;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.ToArray: TArray<T>;
begin
  Result := Copy(fItems);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.ToEnumerable: TEnumerable<T>;
begin
  Result := TSequenceEnumerable<T>.Create(Self);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.ToList: TList<T>;
begin
  Result := TList<T>.Create(fItems);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.ToIndex: TIndex<T>;
begin
  Result := Self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.GetEnumerator: TSequenceEnumerator<T>;
begin
  Result := TSequenceEnumerator<T>.Create(fItems);
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TSequence<T>.Implicit(const aSource: array of T): TSequence<T>;
begin
  SetLength(Result.fItems, Length(aSource));

  for var i := 0 to Pred(Length(aSource)) do
    Result.fItems[i] := aSource[i];
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TSequence<T>.Implicit(const aSource: TArray<T>): TSequence<T>;
begin
  Result.fItems := Copy(aSource);
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TSequence<T>.Implicit(const aSource: TEnumerable<T>): TSequence<T>;
begin
  Result.fItems := if Assigned(aSource) then aSource.ToArray else nil;
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TSequence<T>.Implicit(const aSource: TEnumerator<T>): TSequence<T>;
begin
 if not Assigned(aSource) then
  begin
    Result.fItems := nil;
    exit;
  end;

  var list := TList<T>.Create;
  try
    while aSource.MoveNext do
      list.Add(aSource.Current);

    Result.fItems := list.ToArray;
  finally
    list.Free;
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TSequence<T>.Implicit(const aSource: TSequence<T>): TArray<T>;
begin
  Result := Copy(aSource.fItems);
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TSequence<T>.Implicit(const aSource: TIndex<T>): TSequence<T>;
begin
  Result.fItems := aSource.ToArray;
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TSequence<T>.Implicit(const aSource: TSequence<T>): TIndex<T>;
begin
  Result := TIndex<T>.From(aSource.fItems,0,aSource.Count);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TSequence<T>.From(const aSource: TIndex<T>; const aStartIndex, aLength: integer): TSequence<T>;
begin
  Result := TCx.Sequence<T>(aSource,aStartIndex,aLength);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TSequence<T>.From(const aSource: TIndex<T>; const aIndices: array of integer): TSequence<T>;
begin
  Result := TCx.Sequence<T>(aSource,aIndices);
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TSequence<T>.Add(const aLeft, aRight: TSequence<T>): TSequence<T>;
begin
  Result := aLeft.Concat(aRight);
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TSequence<T>.Add(const aLeft: TSequence<T>; const aRight: array of T): TSequence<T>;
begin
  Result := TCx.Concat<T>(aLeft, aRight);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.Any(const aPredicate: TConstPredicate<T>): boolean;
begin
  Result := TCx.Any<T>(Self, aPredicate);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.All(const aPredicate: TConstPredicate<T>): boolean;
begin
  Result := TCx.All<T>(Self, aPredicate);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.BinarySearch(const aItem: T; const aComparer: IComparer<T>): integer;
begin
  Result := TCx.BinarySearch<T>(Self, aItem, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.Choose<R>(const aFunc: TConstFunc<T, TOption<R>>): TSequence<R>;
begin
  Result := TCx.Choose<T, R>(Self, aFunc);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.Combine<U,R>(
  const aOther: TIndex<U>;
  const aPredicateMapper: TConstFunc<T,U,TOption<R>>): TSequence<R>;
begin
  Result := TCx.Combine<T,U,R>(Self,aOther,aPredicateMapper);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.Concat(const aSource: TSequence<T>): TSequence<T>;
begin
  Result := TCx.Concat<T>(Self, aSource);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.Concat(const aSource: array of T): TSequence<T>;
begin
  Result := TCx.Concat<T>(Self, TLx.Arr<T>(aSource));
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.Contains(const aItem: T; const aComparer: IEqualityComparer<T>): boolean;
begin
  Result := TCx.Contains<T>(Self, aItem, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.CountOf(const aItem: T; const aComparer: IEqualityComparer<T>): integer;
begin
  Result := TCx.CountOf<T>(Self, aItem, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.CountWhere(const aPredicate: TConstPredicate<T>): integer;
begin
  Result := TCx.CountWhere<T>(Self, aPredicate);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.Difference(const aSource: TSequence<T>; const aComparer: IEqualityComparer<T>): TSequence<T>;
begin
  Result := TCx.Difference<T>(Self, aSource, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.Distinct(const aComparer: IEqualityComparer<T>): TSequence<T>;
begin
  Result := TCx.Distinct<T>(Self, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.DistinctBy<K>(
  const aKeySelector: TConstFunc<T,K>;
  const aComparer: IEqualityComparer<K>): TSequence<T>;
begin
  Result := TCx.DistinctBy<T,K>(Self,aKeySelector,aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.EndsWith(const aPattern: TSequence<T>; const aComparer: IEqualityComparer<T>): boolean;
begin
  Result := TCx.EndsWith<T>(Self, aPattern, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TSequence<T>.Equal(const aLeft, aRight: TSequence<T>): boolean;
begin
  Result := aLeft.SequenceEqual(aRight);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.Evaluate<R>(const aFunc: TConstFunc<TIndex<T>, R>): R;
begin
  Ensure.IsTrue(Assigned(aFunc),'Evaluation function must be assigned');
  Result := aFunc(ToIndex);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.Find(const aPredicate: TConstPredicate<T>): TOption<T>;
begin
  Result := TCx.First<T>(Self, aPredicate);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.FindIndex(const aPredicate: TConstPredicate<T>): integer;
begin
  Result := TCx.FindIndex<T>(Self, aPredicate);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.First: TOption<T>;
begin
  Result := TCx.First<T>(Self);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.FlatMap<R>(const aFunc: TConstFunc<T, TArray<R>>): TSequence<R>;
begin
  Result := TCx.FlatMap<T, R>(Self, aFunc);
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TSequence<T>.ForEach(const aAction: TConstProc<T>);
begin
  TCx.ForEach<T>(Self, aAction);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.IndexMap<R>(const aFunc: TConstFunc<TIndex<T>, integer, R>): TSequence<R>;
begin
  Result := TCx.IndexMap<T, R>(TIndex<T>.From(fItems, 0, Count), aFunc);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.IndexOf(const aItem: T; const aComparer: IEqualityComparer<T>): integer;
begin
  Result := TCx.IndexOf<T>(Self, aItem, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.Intersect(const aSource: TSequence<T>; const aComparer: IEqualityComparer<T>): TSequence<T>;
begin
  Result := TCx.Intersect<T>(Self, aSource, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.IsSorted(const aComparer: IComparer<T>): boolean;
begin
  Result := TCx.IsSorted<T>(Self, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.Last: TOption<T>;
begin
  Result := TCx.Last<T>(Self);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.Map<R>(const aFunc: TConstFunc<T, R>): TSequence<R>;
begin
  Result := TCx.Map<T, R>(Self, aFunc);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.Merge(const aSource: TSequence<T>; const aComparer: IComparer<T>): TSequence<T>;
begin
  Result := TCx.Merge<T>(Self, aSource, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.None(const aPredicate: TConstPredicate<T>): boolean;
begin
  Result := TCx.None<T>(Self, aPredicate);
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TSequence<T>.NotEqual(const aLeft, aRight: TSequence<T>): boolean;
begin
  Result := not aLeft.SequenceEqual(aRight);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.Pairwise<R>(const aFunc: TConstFunc<T,T,R>): TSequence<R>;
begin
  Result := TCx.Pairwise<T,R>(Self,aFunc);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.Reject(const aPredicate: TConstPredicate<T>): TSequence<T>;
begin
  Result := TCx.Reject<T>(Self, aPredicate);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.Replace(const aOldValue, aNewValue: T; const aComparer: IEqualityComparer<T>): TSequence<T>;
begin
  Result := TCx.Replace<T>(Self,aOldValue,aNewValue,aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.Reverse: TSequence<T>;
begin
  Result := TCx.Reverse<T>(Self);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.Scan<R>(const aSeed: R; const aFunc: TConstFunc<R,T,R>): TSequence<R>;
begin
  Result := TCx.Scan<T,R>(Self,aSeed,aFunc);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.Scan(const aFunc: TConstFunc<T,T,T>): TSequence<T>;
begin
  Result := TCx.Scan<T>(Self,aFunc);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.Select(const aPredicate: TConstPredicate<T>): TSequence<T>;
begin
  Result := TCx.Select<T>(Self, aPredicate);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.SequenceEqual(const aSource: TSequence<T>; const aComparer: IEqualityComparer<T>): boolean;
begin
  Result := TCx.SequenceEqual<T>(Self, aSource, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.SequenceTransform<R>(const aFunc: TConstFunc<TIndex<T>, TIndex<R>>): TSequence<R>;
begin
  Ensure.IsTrue(Assigned(aFunc),'Transformation function must be assigned');

  var index := aFunc(ToIndex);

  Ensure.IsTrue(
    (index.fSource = idxArray) and
    (index.fSourceLow = 0) and
    (index.fCount = Length(index.fArray)),
    'Transformation must return an entire array-backed sequence');

  Result.Use(index.fArray);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.Share: TArray<T>;
begin
  Result := fItems;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.Single: TOption<T>;
begin
  Result := TCx.Single<T>(Self);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.Single(const aPredicate: TConstPredicate<T>): TOption<T>;
begin
  Result := TCx.Single<T>(Self, aPredicate);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.Skip(const aCount: integer): TSequence<T>;
begin
  Result := TCx.Skip<T>(Self, aCount);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.SkipWhile(const aPredicate: TConstPredicate<T>): TSequence<T>;
begin
  Result := TCx.SkipWhile<T>(Self, aPredicate);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.Sort(const aComparer: IComparer<T>): TSequence<T>;
begin
  Result := TCx.Sort<T>(Self, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.SortBy<K>(const aKeySelector: TConstFunc<T,K>; const aComparer: IComparer<K>): TSequence<T>;
begin
  Result := TCx.SortBy<T,K>(Self,aKeySelector,aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.StartsWith(const aPattern: TSequence<T>; const aComparer: IEqualityComparer<T>): boolean;
begin
  Result := TCx.StartsWith<T>(Self, aPattern, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.Sub(const aStartIndex, aLength: integer): TSequence<T>;
begin
  Result := TCx.Sequence<T>(Self, aStartIndex, aLength);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.Sub(const aIndices: array of integer): TSequence<T>;
begin
  Result := TCx.Sequence<T>(Self, aIndices);
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TSequence<T>.Subtract(const aLeft, aRight: TSequence<T>): TSequence<T>;
begin
  Result := TCx.Exclude<T>(aLeft, aRight);
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TSequence<T>.Subtract(const aLeft: TSequence<T>; const aRight: array of T): TSequence<T>;
begin
  var other: TSequence<T> := aRight;

  Result := TCx.Exclude<T>(aLeft, other);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.Take(const aCount: integer): TSequence<T>;
begin
  Result := TCx.Take<T>(Self, aCount);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.TakeWhile(const aPredicate: TConstPredicate<T>): TSequence<T>;
begin
  Result := TCx.TakeWhile<T>(Self, aPredicate);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.Transform<R>(const aFunc: TConstFunc<TIndex<T>, TIndex<R>>): TSequence<R>;
begin
  Ensure.IsTrue(Assigned(aFunc), 'Transformation function must be assigned');
  Result := aFunc(ToIndex);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.Union(const aSource: TSequence<T>; const aComparer: IEqualityComparer<T>): TSequence<T>;
begin
  Result := TCx.Union<T>(Self, aSource, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequence<T>.Zip<U,R>(const aSecond: Tindex<U>; const aFunc: TConstFunc<T,U,R>): TSequence<R>;
begin
  Result := TCx.Zip<T,U,R>(Self,aSecond,aFunc);
end;

{ TSpan<T> }

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.GetEnumerator: TViewEnumerator<T>;
begin
  Result := TViewEnumerator<T>.Create(fSource, fList, fArray, fSourceLow, fSourceHigh);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.GetHasItems: boolean;
begin
  Result := fCount > 0;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.GetIsEmpty: Boolean;
begin
  Result := fCount = 0;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.GetItem(const aIndex: Integer): T;
begin
  Ensure.IsTrue((aIndex >= 0) and (aIndex < fCount), 'Index out of range');

  var idx := fSourceLow + aIndex;

  if fSource = idxArray then
    Result := fArray[idx]
  else
    Result := fList[idx];
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.GetFirst: T;
begin
  Result := GetItem(0);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.GetLast: T;
begin
  Result := GetItem(Pred(fCount));
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.GetLow: integer;
begin
  Result := 0;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.GetHigh: integer;
begin
  Result := Pred(fCount);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.ItemAt(const aIndex: integer): TOption<T>;
begin
  if (aIndex >= 0) and (aIndex < Count) then
    Result := GetItem(aIndex)
  else
    Result.SetNone;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.ToArray: TArray<T>;
begin
  SetLength(Result, fCount);

  if fCount = 0 then exit;

  for var i := Low to High do
    Result[i] := GetItem(i);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.ToList: TList<T>;
begin
  Result := TList<T>.Create;
  try
    Result.Capacity := fCount;

   for var i := Low to High do
      Result.Add(GetItem(i));
  except
    Result.Free;
    raise;
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.ToEnumerable: TEnumerable<T>;
begin
  Result := TSpanEnumerable<T>.Create(Self);
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TSpan<T>.Clear;
begin
  fArray := nil;
  fList := nil;
  fSource := idxArray;
  fSourceLow := 0;
  fSourceHigh := 0;
  fCount := 0;
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TSpan<T>.Implicit(const aSource: TArray<T>): TSpan<T>;
begin
  if Length(aSource) = 0 then
  begin
    Result.Clear;
    exit;
  end;

  Result.fArray      := aSource;
  Result.fList       := nil;
  Result.fSource     := idxArray;
  Result.fSourceLow  := 0;
  Result.fSourceHigh := Length(aSource) - 1;
  Result.fCount      := Length(aSource);
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TSpan<T>.Implicit(const aSource: TList<T>): TSpan<T>;
begin
  var count := if Assigned(aSource) then aSource.Count else 0;

  if count = 0 then
  begin
    Result.Clear;
    exit;
  end;

  Result.fArray      := nil;
  Result.fList       := aSource;
  Result.fSource     := idxList;
  Result.fSourceLow  := 0;
  Result.fSourceHigh := Pred(count);
  Result.fCount      := count;
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TSpan<T>.Implicit(const aSource: array of T): TSpan<T>;
begin
  var len := Length(aSource);

  if len = 0 then
  begin
    Result.Clear;
    exit;
  end;

  SetLength(Result.fArray, len);

  for var i := 0 to Pred(len) do
    Result.fArray[i] := aSource[i];

  Result.fList := nil;
  Result.fSource := idxArray;
  Result.fSourceLow := 0;
  Result.fSourceHigh := len - 1;
  Result.fCount := len;
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TSpan<T>.Implicit(const aSource: TSpan<T>): TSequence<T>;
begin
  Result.fItems := aSource.ToArray;
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TSpan<T>.Implicit(const aSource: TSequence<T>): TSpan<T>;
begin
  if aSource.IsEmpty then
  begin
    Result.Clear;
    exit;
  end;

  Result.fSource      := idxArray;
  Result.fList        := nil;
  Result.fArray       := aSource.fItems;
  Result.fSourceLow   := 0;
  Result.fSourceHigh  := Pred(aSource.Count);
  Result.fCount       := aSource.Count;
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TSpan<T>.Implicit(const aSource: TSlice<T>): TSpan<T>;
begin
  Result.fArray      := aSource.fArray;
  Result.fList       := aSource.fList;
  Result.fSource     := aSource.fSource;
  Result.fSourceLow  := aSource.fSourceLow;
  Result.fSourceHigh := aSource.fSourceHigh;
  Result.fCount      := aSource.fCount;
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TSpan<T>.Implicit(const aSource: TIndex<T>): TSpan<T>;
begin
  if aSource.IsEmpty then
  begin
    Result.Clear;
    Exit;
  end;

  Result.fSource := aSource.fSource;
  Result.fArray := aSource.fArray;
  Result.fList := aSource.fList;
  Result.fSourceLow := aSource.fSourceLow;
  Result.fSourceHigh := aSource.fSourceLow + Pred(aSource.fCount);
  Result.fCount := aSource.fCount;
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TSpan<T>.Implicit(const aSource: TSpan<T>): TIndex<T>;
begin
  Result := aSource.ToIndex;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.ToIndex: TIndex<T>;
begin
  Result.fSource := fSource;
  Result.fArray := fArray;
  Result.fList := fList;
  Result.fSourceLow := fSourceLow;
  Result.fCount := fCount;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TSpan<T>.From(const aSource: TList<T>; const aLow, aHigh: integer): TSpan<T>;
begin
  Ensure.IsTrue(Assigned(aSource), 'Source list is nil');

  Ensure.IsGreater(-1, aLow, 'Start index must be >= 0')
        .IsLess(aSource.Count, aHigh, 'End index must be < length')
        .IsGreaterOrEqual(aLow, aHigh, 'End index must be >= start');

  Result.fList       := aSource;
  Result.fArray      := nil;
  Result.fSource     := idxList;
  Result.fSourceLow  := aLow;
  Result.fSourceHigh := aHigh;
  Result.fCount      := 1 + aHigh - aLow;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TSpan<T>.From(const aSource: TArray<T>; const aLow, aHigh: integer): TSpan<T>;
begin
  Ensure.IsTrue(Assigned(aSource), 'Source array is nil')
        .IsGreater(-1, aLow, 'Start index must be >= 0')
        .IsLess(Length(aSource), aHigh, 'End index must be < length')
        .IsGreaterOrEqual(aLow, aHigh, 'End index must be >= start');

  Result.fArray      := aSource;
  Result.fList       := nil;
  Result.fSource     := idxArray;
  Result.fSourceLow  := aLow;
  Result.fSourceHigh := aHigh;
  Result.fCount      := 1 + aHigh - aLow;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TSpan<T>.From(const aSource: TIndex<T>; const aLow, aHigh: integer): TSpan<T>;
begin
  Ensure.IsTrue(aLow >= 0, 'Start index must be >= 0')
        .IsTrue(aHigh < aSource.Count, 'End index must be < count')
        .IsTrue(aHigh >= aLow, 'End index must be >= start');

  Result.fArray      := aSource.fArray;
  Result.fList       := aSource.fList;
  Result.fSource     := aSource.fSource;
  Result.fSourceLow  := aSource.fSourceLow + aLow;
  Result.fSourceHigh := aSource.fSourceLow + aHigh;
  Result.fCount      := 1 + aHigh - aLow;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.Any(const aPredicate: TConstPredicate<T>): boolean;
begin
  Result := TCx.Any<T>(Self, aPredicate);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.All(const aPredicate: TConstPredicate<T>): boolean;
begin
  Result := TCx.All<T>(Self, aPredicate);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.BinarySearch(const aItem: T; const aComparer: IComparer<T>): integer;
begin
  Result := TCx.BinarySearch<T>(Self, aItem, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.Choose<R>(const aFunc: TConstFunc<T, TOption<R>>): TSequence<R>;
begin
  Result := TCx.Choose<T, R>(Self, aFunc);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.Combine<U,R>(
  const aOther: TIndex<U>;
  const aPredicateMapper: TConstFunc<T,U,TOption<R>>): TSequence<R>;
begin
  Result := TCx.Combine<T,U,R>(Self,aOther,aPredicateMapper);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.Concat(const aSource: TIndex<T>): TSequence<T>;
begin
  Result := TCx.Concat<T>(Self, aSource);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.Contains(const aItem: T; const aComparer: IEqualityComparer<T>): boolean;
begin
  Result := TCx.Contains<T>(Self, aItem, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.CountOf(const aItem: T; const aComparer: IEqualityComparer<T>): integer;
begin
  Result := TCx.CountOf<T>(Self, aItem, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.CountWhere(const aPredicate: TConstPredicate<T>): integer;
begin
  Result := TCx.CountWhere<T>(Self, aPredicate);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.Difference(const aSource: TIndex<T>; const aComparer: IEqualityComparer<T>): TSequence<T>;
begin
  Result := TCx.Difference<T>(Self, aSource, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.Distinct(const aComparer: IEqualityComparer<T>): TSequence<T>;
begin
  Result := TCx.Distinct<T>(Self, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.DistinctBy<K>(
  const aKeySelector: TConstFunc<T,K>;
  const aComparer: IEqualityComparer<K>): TSequence<T>;
begin
  Result := TCx.DistinctBy<T,K>(Self,aKeySelector,aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.EndsWith(const aPattern: TIndex<T>; const aComparer: IEqualityComparer<T>): boolean;
begin
  Result := TCx.EndsWith<T>(Self, aPattern, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.Evaluate<R>(const aFunc: TConstFunc<TIndex<T>,R>): R;
begin
  Ensure.IsTrue(Assigned(aFunc),'Evaluation function must be assigned');
  Result := aFunc(ToIndex);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.Find(const aPredicate: TConstPredicate<T>): TOption<T>;
begin
  Result := TCx.First<T>(Self, aPredicate);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.FindIndex(const aPredicate: TConstPredicate<T>): integer;
begin
  Result := TCx.FindIndex<T>(Self, aPredicate);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.First: TOption<T>;
begin
  Result := TCx.First<T>(Self);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.FlatMap<R>(const aFunc: TConstFunc<T, TArray<R>>): TSequence<R>;
begin
  Result := TCx.FlatMap<T, R>(Self, aFunc);
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TSpan<T>.ForEach(const aAction: TConstProc<T>);
begin
  TCx.ForEach<T>(Self, aAction);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.IndexMap<R>(const aFunc: TConstFunc<TIndex<T>, integer, R>): TSequence<R>;
begin
  case fSource of
    idxArray:
      Result := TCx.IndexMap<T,R>(TIndex<T>.From(fArray,fSourceLow,fCount),aFunc);
    else
      Result := TCx.IndexMap<T,R>(TIndex<T>.From(fList,fSourceLow,fCount),aFunc);
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.IndexOf(const aItem: T; const aComparer: IEqualityComparer<T>): integer;
begin
  Result := TCx.IndexOf<T>(Self, aItem, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.Intersect(const aSource: TIndex<T>; const aComparer: IEqualityComparer<T>): TSequence<T>;
begin
  Result := TCx.Intersect<T>(Self, aSource, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.IsSorted(const aComparer: IComparer<T>): boolean;
begin
  Result := TCx.IsSorted<T>(Self, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.Last: TOption<T>;
begin
  Result := TCx.Last<T>(Self);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.Map<R>(const aFunc: TConstFunc<T, R>): TSequence<R>;
begin
  Result := TCx.Map<T, R>(Self, aFunc);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.Merge(const aSource: TIndex<T>; const aComparer: IComparer<T>): TSequence<T>;
begin
  Result := TCx.Merge<T>(Self, aSource, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.None(const aPredicate: TConstPredicate<T>): boolean;
begin
  Result := TCx.None<T>(Self, aPredicate);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.Pairwise<R>(const aFunc: TConstFunc<T,T,R>): TSequence<R>;
begin
  Result := TCx.Pairwise<T,R>(Self,aFunc);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.Reject(const aPredicate: TConstPredicate<T>): TSequence<T>;
begin
  Result := TCx.Reject<T>(Self, aPredicate);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.Replace(const aOldValue, aNewValue: T; const aComparer: IEqualityComparer<T>): TSequence<T>;
begin
  Result := TCx.Replace<T>(Self,aOldValue,aNewValue,aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.Reverse: TSequence<T>;
begin
  Result := TCx.Reverse<T>(Self);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.Scan<R>(const aSeed: R; const aFunc: TConstFunc<R,T,R>): TSequence<R>;
begin
  Result := TCx.Scan<T,R>(Self,aSeed,aFunc);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.Scan(const aFunc: TConstFunc<T,T,T>): TSequence<T>;
begin
  Result := TCx.Scan<T>(Self,aFunc);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.Select(const aPredicate: TConstPredicate<T>): TSequence<T>;
begin
  Result := TCx.Select<T>(Self, aPredicate);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.SequenceEqual(const aSource: TIndex<T>; const aComparer: IEqualityComparer<T>): boolean;
begin
  Result := TCx.SequenceEqual<T>(Self, aSource, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.SequenceTransform<R>(const aFunc: TConstFunc<TIndex<T>, TIndex<R>>): TSequence<R>;
begin
  Ensure.IsTrue(Assigned(aFunc),'Transformation function must be assigned');

  var index := aFunc(ToIndex);

  Ensure.IsTrue(
    (index.fSource = idxArray) and
    (index.fSourceLow = 0) and
    (index.fCount = Length(index.fArray)),
    'Transformation must return an entire array-backed sequence');

  Result.Use(index.fArray);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.Single: TOption<T>;
begin
  Result := TCx.Single<T>(Self);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.Single(const aPredicate: TConstPredicate<T>): TOption<T>;
begin
  Result := TCx.Single<T>(Self, aPredicate);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.Skip(const aCount: integer): TSequence<T>;
begin
  Result := TCx.Skip<T>(Self, aCount);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.SkipWhile(const aPredicate: TConstPredicate<T>): TSequence<T>;
begin
  Result := TCx.SkipWhile<T>(Self, aPredicate);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.Sort(const aComparer: IComparer<T>): TSequence<T>;
begin
  Result := TCx.Sort<T>(Self, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.SortBy<K>(const aKeySelector: TConstFunc<T,K>; const aComparer: IComparer<K>): TSequence<T>;
begin
  Result := TCx.SortBy<T,K>(Self,aKeySelector,aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.StartsWith(const aPattern: TIndex<T>; const aComparer: IEqualityComparer<T>): boolean;
begin
  Result := TCx.StartsWith<T>(Self, aPattern, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.Sub(const aStartIndex, aLength: integer): TSequence<T>;
begin
  Result := TCx.Sequence<T>(Self, aStartIndex, aLength);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.Sub(const aIndices: array of integer): TSequence<T>;
begin
  Result := TCx.Sequence<T>(Self, aIndices);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.SubSpan(const aStartIndex, aLength: integer): TSpan<T>;
begin
  Result := TCx.Span<T>(Self, aStartIndex, aLength);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.Take(const aCount: integer): TSequence<T>;
begin
  Result := TCx.Take<T>(Self, aCount);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.TakeWhile(const aPredicate: TConstPredicate<T>): TSequence<T>;
begin
  Result := TCx.TakeWhile<T>(Self, aPredicate);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.Transform<R>(const aFunc: TConstFunc<TIndex<T>,TIndex<R>>): TSequence<R>;
begin
  Ensure.IsTrue(Assigned(aFunc),'Transformation function must be assigned');
  Result := aFunc(ToIndex);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.Union(const aSource: TIndex<T>; const aComparer: IEqualityComparer<T>): TSequence<T>;
begin
  Result := TCx.Union<T>(Self, aSource, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpan<T>.Zip<U,R>(const aSecond: TIndex<U>; const aFunc: TConstFunc<T,U,R>): TSequence<R>;
begin
  Result := TCx.Zip<T,U,R>(Self,aSecond,aFunc);
end;

{ TSlice<T> }

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.GetEnumerator: TViewEnumerator<T>;
begin
  Result := TViewEnumerator<T>.Create(fSource, fList, fArray, fSourceLow, fSourceHigh);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.GetHasItems: boolean;
begin
  Result := fCount > 0;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.GetIsEmpty: Boolean;
begin
  Result := fCount = 0;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.GetFirst: T;
begin
  Result := GetItem(0);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.GetLast: T;
begin
  Result := GetItem(Pred(fCount));
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.GetLow: integer;
begin
  Result := 0;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.GetHigh: integer;
begin
  Result := Pred(fCount);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.GetItem(const aIndex: Integer): T;
begin
  Ensure.IsTrue((aIndex >= 0) and (aIndex < fCount), 'Index out of range');

  var idx := fSourceLow + aIndex;

  if fSource = idxArray then
    Result := fArray[idx]
  else
    Result := fList[idx];
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TSlice<T>.SetItem(const aIndex: integer; const aItem: T);
begin
  Ensure.IsTrue((aIndex >= 0) and (aIndex < fCount), 'Index out of range');

  var idx := fSourceLow + aIndex;

  if fSource = idxArray then
    fArray[idx] := aItem
  else
    fList[idx] := aItem;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.ToArray: TArray<T>;
begin
  SetLength(Result, fCount);

  for var i := Low to High do
    Result[i] := GetItem(i);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.ToList: TList<T>;
begin
  Result := TList<T>.Create;
  try
    Result.Capacity := fCount;

    for var i := Low to High do
      Result.Add(GetItem(i));
  except
    Result.Free;
    raise;
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.ToIndex: TIndex<T>;
begin
  Result.fSource := fSource;
  Result.fArray := fArray;
  Result.fList := fList;
  Result.fSourceLow := fSourceLow;
  Result.fCount := fCount;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.ToEnumerable: TEnumerable<T>;
begin
  Result := TSliceEnumerable<T>.Create(Self);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.ItemAt(const aIndex: integer): TOption<T>;
begin
  if (aIndex >= 0) and (aIndex < Count) then
    Result := GetItem(aIndex)
  else
    Result.SetNone;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TSlice<T>.Clear;
begin
  fArray := nil;
  fList := nil;
  fSource := idxArray;
  fSourceLow := 0;
  fSourceHigh := 0;
  fCount := 0;
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TSlice<T>.Implicit(const aSource: TArray<T>): TSlice<T>;
begin
  var count := Length(aSource);

  if count = 0 then
  begin
    Result.Clear;
    exit;
  end;

  Result.fArray      := aSource;
  Result.fList       := nil;
  Result.fSource     := idxArray;
  Result.fSourceLow  := 0;
  Result.fSourceHigh := Pred(count);
  Result.fCount      := count;
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TSlice<T>.Implicit(const aSource: TList<T>): TSlice<T>;
begin
  var count := if Assigned(aSource) then aSource.Count else 0;

  if count = 0 then
  begin
    Result.Clear;
    exit;
  end;

  Result.fArray      := nil;
  Result.fList       := aSource;
  Result.fSource     := idxList;
  Result.fSourceLow  := 0;
  Result.fSourceHigh := Pred(count);
  Result.fCount      := count;
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TSlice<T>.Implicit(const aSource: array of T): TSlice<T>;
begin
  var count := Length(aSource);

  if count = 0 then
  begin
    Result.Clear;
    exit;
  end;

  SetLength(Result.fArray, count);

  for var i := 0 to Pred(count) do
    Result.fArray[i] := aSource[i];

  Result.fList := nil;
  Result.fSource := idxArray;
  Result.fSourceLow := 0;
  Result.fSourceHigh := Pred(count);
  Result.fCount := count;
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TSlice<T>.Implicit(const aSource: TSlice<T>): TSequence<T>;
begin
  Result.fItems := aSource.ToArray;
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TSlice<T>.Implicit(const aSource: TSequence<T>): TSlice<T>;
begin
  if aSource.IsEmpty then
  begin
    Result.Clear;
    exit;
  end;

  Result.fSource      := idxArray;
  Result.fList        := nil;
  Result.fArray       := aSource.fItems;
  Result.fSourceLow   := 0;
  Result.fSourceHigh  := Pred(aSource.Count);
  Result.fCount       := aSource.Count;
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TSlice<T>.Implicit(const aSource: TSlice<T>): TIndex<T>;
begin
  Result := aSource.ToIndex;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TSlice<T>.From(const aSource: TList<T>; const aLow, aHigh: integer): TSlice<T>;
begin
  Ensure.IsTrue(Assigned(aSource), 'Source list is nil');

  Ensure.IsGreater(-1, aLow, 'Start index must be >= 0')
        .IsLess(aSource.Count, aHigh, 'End index must be < length')
        .IsGreaterOrEqual(aLow, aHigh, 'End index must be >= start');

  Result.fList       := aSource;
  Result.fArray      := nil;
  Result.fSource     := idxList;
  Result.fSourceLow  := aLow;
  Result.fSourceHigh := aHigh;
  Result.fCount      := 1 + aHigh - aLow;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TSlice<T>.From(const aSource: TArray<T>; const aLow, aHigh: integer): TSlice<T>;
begin
  Ensure.IsTrue(Assigned(aSource), 'Source array is nil')
        .IsGreater(-1, aLow, 'Start index must be >= 0')
        .IsLess(Length(aSource), aHigh, 'End index must be < length')
        .IsGreaterOrEqual(aLow, aHigh, 'End index must be >= start');

  Result.fArray      := aSource;
  Result.fList       := nil;
  Result.fSource     := idxArray;
  Result.fSourceLow  := aLow;
  Result.fSourceHigh := aHigh;
  Result.fCount      := 1 + aHigh - aLow;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.Any(const aPredicate: TConstPredicate<T>): boolean;
begin
  Result := TCx.Any<T>(self, aPredicate);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.All(const aPredicate: TConstPredicate<T>): boolean;
begin
  Result := TCx.All<T>(self, aPredicate);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.BinarySearch(const aItem: T; const aComparer: IComparer<T>): integer;
begin
  Result := TCx.BinarySearch<T>(Self, aItem, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.Choose<R>(const aFunc: TConstFunc<T, TOption<R>>): TSequence<R>;
begin
  Result := TCx.Choose<T, R>(Self, aFunc);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.Combine<U,R>(
  const aOther: TIndex<U>;
  const aPredicateMapper: TConstFunc<T,U,TOption<R>>): TSequence<R>;
begin
  Result := TCx.Combine<T,U,R>(Self,aOther,aPredicateMapper);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.Concat(const aSource: TIndex<T>): TSequence<T>;
begin
  Result := TCx.Concat<T>(Self,aSource);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.CopyFrom(const aSource: TIndex<T>): TSlice<T>;
begin
  TCx.CopyFromIn<T>(self, aSource);
  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.Contains(const aItem: T; const aComparer: IEqualityComparer<T>): boolean;
begin
  Result := TCx.Contains<T>(self, aItem, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.CountOf(const aItem: T; const aComparer: IEqualityComparer<T>): integer;
begin
  Result := TCx.CountOf<T>(self, aItem, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.CountWhere(const aPredicate: TConstPredicate<T>): integer;
begin
  Result := TCx.CountWhere<T>(self, aPredicate);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.Difference(const aSource: TIndex<T>; const aComparer: IEqualityComparer<T>): TSequence<T>;
begin
  Result := TCx.Difference<T>(Self,aSource,aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.Distinct(const aComparer: IEqualityComparer<T>): TSequence<T>;
begin
  Result := TCx.Distinct<T>(Self,aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.DistinctBy<K>(
  const aKeySelector: TConstFunc<T,K>;
  const aComparer: IEqualityComparer<K>): TSequence<T>;
begin
  Result := TCx.DistinctBy<T,K>(Self,aKeySelector,aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.EndsWith(const aPattern: TIndex<T>; const aComparer: IEqualityComparer<T>): boolean;
begin
  Result := TCx.EndsWith<T>(self, aPattern, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.Evaluate<R>(const aFunc: TConstFunc<TIndex<T>,R>): R;
begin
  Ensure.IsTrue(Assigned(aFunc),'Evaluation function must be assigned');
  Result := aFunc(ToIndex);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.Fill(const aValue: T): TSlice<T>;
begin
  TCx.FillIn<T>(self, aValue);
  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.FillWith(const aGenerator: TConstFunc<integer,T>): TSlice<T>;
begin
  TCx.FillWithIn<T>(self, aGenerator);
  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.Find(const aPredicate: TConstPredicate<T>): TOption<T>;
begin
  Result := TCx.First<T>(self, aPredicate);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.FindIndex(const aPredicate: TConstPredicate<T>): integer;
begin
  Result := TCx.FindIndex<T>(self, aPredicate);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.First: TOption<T>;
begin
  Result := TCx.First<T>(self);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.FlatMap<R>(const aFunc: TConstFunc<T, TArray<R>>): TSequence<R>;
begin
  Result := TCx.FlatMap<T, R>(Self, aFunc);
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TSlice<T>.ForEach(const aAction: TConstProc<T>);
begin
  TCx.ForEach<T>(self, aAction);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.IndexMap<R>(const aFunc: TConstFunc<TIndex<T>, integer, R>): TSequence<R>;
begin
  Result := TCx.IndexMap<T,R>(Self,aFunc);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.IndexOf(const aItem: T; const aComparer: IEqualityComparer<T>): integer;
begin
  Result := TCx.IndexOf<T>(self, aItem, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.Intersect(const aSource: TIndex<T>; const aComparer: IEqualityComparer<T>): TSequence<T>;
begin
  Result := TCx.Intersect<T>(Self,aSource,aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.IsSorted(const aComparer: IComparer<T>): boolean;
begin
  Result := TCx.IsSorted<T>(self, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.Last: TOption<T>;
begin
  Result := TCx.Last<T>(self);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.Map<R>(const aFunc: TConstFunc<T,R>): TSequence<R>;
begin
  Result := TCx.Map<T,R>(Self,aFunc);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.Merge(const aSource: TIndex<T>; const aComparer: IComparer<T>): TSequence<T>;
begin
  Result := TCx.Merge<T>(Self,aSource,aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.Move(const aFromIndex, aToIndex: integer): TSlice<T>;
begin
  TCx.MoveIn<T>(self, aFromIndex, aToIndex);
  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.None(const aPredicate: TConstPredicate<T>): boolean;
begin
  Result := TCx.None<T>(self, aPredicate);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.NextPermutation(const aComparer: IComparer<T>): boolean;
begin
  Result := TCx.NextPermutation<T>(Self, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.Pairwise<R>(const aFunc: TConstFunc<T,T,R>): TSequence<R>;
begin
  Result := TCx.Pairwise<T,R>(Self,aFunc);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.Partition(const aPredicate: TConstPredicate<T>): integer;
begin
  Result := TCx.PartitionIn<T>(self, aPredicate);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.PrevPermutation(const aComparer: IComparer<T>): boolean;
begin
  Result := TCx.PrevPermutation<T>(Self, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.Reject(const aPredicate: TConstPredicate<T>): TSequence<T>;
begin
  Result := TCx.Reject<T>(Self, aPredicate);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.Replace(const aOldValue, aNewValue: T; const aComparer: IEqualityComparer<T>): TSlice<T>;
begin
  TCx.ReplaceIn<T>(self, aOldValue, aNewValue, aComparer);
  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.Replace(const aFunc: TConstFunc<T,T>): TSlice<T>;
begin
  TCx.MapIn<T>(self, aFunc);
  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.ReplaceIf(const aPredicate: TConstPredicate<T>; const aValue: T): TSlice<T>;
begin
  TCx.ReplaceIfIn<T>(self, aPredicate, aValue);
  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.Reverse: TSlice<T>;
begin
  TCx.ReverseIn<T>(self);
  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.Rotate(const aOffset: integer): TSlice<T>;
begin
  TCx.RotateIn<T>(Self, aOffset);
  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.Scan<R>(const aSeed: R; const aFunc: TConstFunc<R,T,R>): TSequence<R>;
begin
  Result := TCx.Scan<T,R>(Self,aSeed,aFunc);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.Scan(const aFunc: TConstFunc<T,T,T>): TSequence<T>;
begin
  Result := TCx.Scan<T>(Self,aFunc);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.Select(const aPredicate: TConstPredicate<T>): TSequence<T>;
begin
  Result := TCx.Select<T>(Self, aPredicate);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.SequenceEqual(const aSource: TIndex<T>; const aComparer: IEqualityComparer<T>): boolean;
begin
  Result := TCx.SequenceEqual<T>(Self, aSource, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.SequenceTransform<R>(const aFunc: TConstFunc<TIndex<T>,TIndex<R>>): TSequence<R>;
begin
  Ensure.IsTrue(Assigned(aFunc),'Transformation function must be assigned');

  var index := aFunc(ToIndex);

  Ensure.IsTrue(
    (index.fSource = idxArray) and
    (index.fSourceLow = 0) and
    (index.fCount = Length(index.fArray)),
    'Transformation must return an entire array-backed sequence');

  Result.Use(index.fArray);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.ShiftLeft(const aOffset: Integer; const aValue: T): TSlice<T>;
begin
  TCx.ShiftLeftIn<T>(self, aOffset, aValue);
  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.ShiftRight(const aOffset: Integer; const aValue: T): TSlice<T>;
begin
  TCx.ShiftRightIn<T>(self, aOffset, aValue);
  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.Shuffle: TSlice<T>;
begin
  TCx.ShuffleIn<T>(Self);
  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.Single: TOption<T>;
begin
  Result := TCx.Single<T>(self);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.Single(const aPredicate: TConstPredicate<T>): TOption<T>;
begin
  Result := TCx.Single<T>(self, aPredicate);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.Skip(const aCount: integer): TSequence<T>;
begin
  Result := TCx.Skip<T>(Self, aCount);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.SkipWhile(const aPredicate: TConstPredicate<T>): TSequence<T>;
begin
  Result := TCx.SkipWhile<T>(Self, aPredicate);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.Sort(const aComparer: IComparer<T>): TSlice<T>;
begin
  TCx.SortIn<T>(self, aComparer);
  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.SortBy<K>(const aKeySelector: TConstFunc<T, K>; const aComparer: IComparer<K>): TSlice<T>;
begin
  TCx.SortByIn<T, K>(Self, aKeySelector, aComparer);
  Result := Self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.StartsWith(const aPattern: TIndex<T>; const aComparer: IEqualityComparer<T>): boolean;
begin
  Result := TCx.StartsWith<T>(self, aPattern, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.Sub(const aStartIndex, aLength: integer): TSequence<T>;
begin
  Result := TCx.Sequence<T>(self, aStartIndex, aLength);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.Sub(const aIndices: array of integer): TSequence<T>;
begin
  Result := TCx.Sequence<T>(Self, aIndices);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.SubSlice(const aStartIndex, aLength: integer): TSlice<T>;
begin
  Result := TCx.Slice<T>(self, aStartIndex, aLength);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.Swap(const aFirst, aSecond: integer): TSlice<T>;
begin
  TCx.SwapIn<T>(self, aFirst, aSecond);
  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.SwapRanges(const aFirstIndex, aSecondIndex, aLength: integer): TSlice<T>;
begin
  TCx.SwapRangesIn<T>(self, aFirstIndex, aSecondIndex, aLength);
  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.Take(const aCount: integer): TSequence<T>;
begin
  Result := TCx.Take<T>(Self, aCount);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.TakeWhile(const aPredicate: TConstPredicate<T>): TSequence<T>;
begin
  Result := TCx.TakeWhile<T>(Self, aPredicate);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.Transform<R>(const aFunc: TConstFunc<TIndex<T>,TIndex<R>>): TSequence<R>;
begin
  Ensure.IsTrue(Assigned(aFunc),'Transformation function must be assigned');
  Result := aFunc(ToIndex);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.Union(const aSource: TIndex<T>; const aComparer: IEqualityComparer<T>): TSequence<T>;
begin
  Result := TCx.Union<T>(Self,aSource,aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSlice<T>.Zip<U,R>(const aSecond: TIndex<U>; const aFunc: TConstFunc<T,U,R>): TSequence<R>;
begin
  Result := TCx.Zip<T,U,R>(Self,aSecond,aFunc);
end;

{ TSource }

{----------------------------------------------------------------------------------------------------------------------}
function TSource<T>.GetIsEmpty: Boolean;
begin
  Result := fCount = 0;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSource<T>.GetHasItems: Boolean;
begin
  Result := fCount > 0;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSource<T>.GetEnumerator: TViewEnumerator<T>;
begin
  Result := TViewEnumerator<T>.Create(fSource, fList, fArray, fSourceLow, fSourceLow + Pred(fCount));
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSource<T>.ToArray: TArray<T>;
begin
  SetLength(Result,fCount);

  for var i := Low to High do
    Result[i] := GetItem(i);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSource<T>.ToList: TList<T>;
begin
  Result := TList<T>.Create;
  try
    Result.Capacity := fCount;

    for var i := Low to High do
      Result.Add(GetItem(i));
  except
    Result.Free;
    raise;
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TSource<T>.Implicit(const aSource: TArray<T>): TSource<T>;
begin
  var index: TIndex<T> := aSource;
  Result := index;
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TSource<T>.Implicit(const aSource: TList<T>): TSource<T>;
begin
  var index: TIndex<T> := aSource;
  Result := index;
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TSource<T>.Implicit(const aSource: array of T): TSource<T>;
begin
  var index: TIndex<T> := aSource;
  Result := index;
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TSource<T>.Implicit(const aSource: TIndex<T>): TSource<T>;
begin
  Result.fSource := aSource.fSource;
  Result.fArray := aSource.fArray;
  Result.fList := aSource.fList;
  Result.fSourceLow := aSource.fSourceLow;
  Result.fCount := aSource.fCount;
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TSource<T>.Implicit(const aSource: TSequence<T>): TSource<T>;
begin
  Result.fSource := idxArray;
  Result.fArray := aSource.fItems;
  Result.fList := nil;
  Result.fSourceLow := 0;
  Result.fCount := aSource.Count;
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TSource<T>.Implicit(const aSource: TSlice<T>): TSource<T>;
begin
  Result.fSource := aSource.fSource;
  Result.fArray := aSource.fArray;
  Result.fList := aSource.fList;
  Result.fSourceLow := aSource.fSourceLow;
  Result.fCount := aSource.fCount;
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TSource<T>.Implicit(const aSource: TSpan<T>): TSource<T>;
begin
  Result.fSource := aSource.fSource;
  Result.fArray := aSource.fArray;
  Result.fList := aSource.fList;
  Result.fSourceLow := aSource.fSourceLow;
  Result.fCount := aSource.fCount;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TSource<T>.From(const aSource: TIndex<T>;
  const aStartIndex, aCount: integer): TSource<T>;
begin
  Ensure.IsTrue((aStartIndex >= 0) and (aStartIndex <= aSource.Count) and
    (aCount >= 0), 'Invalid source range');
  Ensure.IsTrue(aCount <= aSource.Count - aStartIndex, 'Invalid source range');

  Result.fSource := aSource.fSource;
  Result.fArray := aSource.fArray;
  Result.fList := aSource.fList;
  Result.fSourceLow := aSource.fSourceLow + aStartIndex;
  Result.fCount := aCount;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSource<T>.ToIndex: TIndex<T>;
begin
  Result.fSource := fSource;
  Result.fArray := fArray;
  Result.fList := fList;
  Result.fSourceLow := fSourceLow;
  Result.fCount := fCount;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSource<T>.ToSequence: TSequence<T>;
begin
  Result.fItems := ToArray;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSource<T>.ToSpan: TSpan<T>;
begin
  if IsEmpty then
  begin
    Result.Clear;
    exit;
  end;

  Result.fSource := fSource;
  Result.fArray := fArray;
  Result.fList := fList;
  Result.fSourceLow := fSourceLow;
  Result.fSourceHigh := fSourceLow + Pred(fCount);
  Result.fCount := fCount;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSource<T>.GetLow: integer;
begin
  Result := 0;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSource<T>.GetHigh: integer;
begin
  Result := Pred(fCount);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSource<T>.GetItem(const aIndex: integer): T;
begin
  Ensure.IsTrue((aIndex >= 0) and (aIndex < fCount), 'Index out of range');

  var index := fSourceLow + aIndex;

  case fSource of
    idxArray: Result := fArray[index]
  else
    Result := fList[index];
  end;
end;

{ TViewEnumerator<T> }

{----------------------------------------------------------------------------------------------------------------------}
constructor TViewEnumerator<T>.Create(
    aSource: TViewSource;
    const aList: TList<T>;
    const aArray: TArray<T>;
    const aLow, aHigh: integer);
begin
  // if the source is empty then there is nothing to enumerate
  var count := 0;

  case aSource of
    idxArray: count := Length(aArray)
  else
    if Assigned(aList) then count := aList.Count;
  end;

  if count = 0 then
  begin
    fPos  := 1;
    fHigh := 0;

    exit;
  end;

  // otherwise we use Delphi High/Low semantics
  fSource  := aSource;
  fList    := aList;
  fArray   := aArray;
  fPos     := aLow - 1;
  fHigh    := aHigh;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TViewEnumerator<T>.DoGetCurrent: T;
begin
  if fSource = idxArray then
    Result := fArray[fPos]
  else
    Result := fList[fPos];
end;

{----------------------------------------------------------------------------------------------------------------------}
function TViewEnumerator<T>.DoMoveNext: Boolean;
begin
  Inc(fPos);
  Result := fPos <= fHigh;
end;

{ TSequenceEnumerable<T> }

{----------------------------------------------------------------------------------------------------------------------}
constructor TSequenceEnumerable<T>.Create(const aSequence: TSequence<T>);
begin
  inherited Create;

  fSequence := aSequence;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSequenceEnumerable<T>.DoGetEnumerator: TEnumerator<T>;
begin
  Result := fSequence.GetEnumerator;
end;

{ TSliceEnumerable<T> }

{----------------------------------------------------------------------------------------------------------------------}
constructor TSliceEnumerable<T>.Create(const aSlice: TSlice<T>);
begin
  inherited Create;

  fSlice := aSlice;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSliceEnumerable<T>.DoGetEnumerator: TEnumerator<T>;
begin
  Result := fSlice.GetEnumerator;
end;

{ TSpanEnumerable<T> }

{----------------------------------------------------------------------------------------------------------------------}
constructor TSpanEnumerable<T>.Create(const aSpan: TSpan<T>);
begin
  inherited Create;

  fSpan := aSpan;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSpanEnumerable<T>.DoGetEnumerator: TEnumerator<T>;
begin
  Result := fSpan.GetEnumerator;
end;

{ TDispose }

{----------------------------------------------------------------------------------------------------------------------}
class procedure TDispose.FreeAll<T>(const aSource: TSpan<T>);
begin
  for var i := 0 to Pred(aSource.Count) do
    aSource[i].Free;
end;

{----------------------------------------------------------------------------------------------------------------------}
class procedure TDispose.FreeAll<T>(const aSource: TSpan<T>; const aProc: TConstProc<T>);
begin
  TCx.ForEach<T>(aSource, aProc);
end;

{----------------------------------------------------------------------------------------------------------------------}
class procedure TDispose.FreeAll<T>(var aSource: TList<T>; const aFreeSource: boolean);
begin
  if not Assigned(aSource) then exit;

  for var i := 0 to Pred(aSource.Count) do
    aSource[i].Free;

  aSource.Clear;

  if aFreeSource then
    FreeAndNil(aSource);
end;

{----------------------------------------------------------------------------------------------------------------------}
class procedure TDispose.FreeAll<K, V>(var aSource: TDictionary<K, V>; const aFreeSource: boolean);
begin
  if not Assigned(aSource) then exit;

  var scope: TScope;

  var keys := scope.Owns(TList<K>.Create(aSource.Keys));

  aSource.Clear;

  for var key in keys do
    aSource[key].Free;

  for var i := 0 to Pred(keys.Count) do
    keys[i].Free;

  if aFreeSource then
    FreeAndNil(aSource);
end;

{----------------------------------------------------------------------------------------------------------------------}
class procedure TDispose.FreeKeys<K, V>(var aSource: TDictionary<K, V>; const aFreeSource: boolean);
begin
  if not Assigned(aSource) then exit;

  var scope: TScope;

  var keys := scope.Owns(TList<K>.Create(aSource.Keys));

  aSource.Clear;

  for var i := 0 to Pred(keys.Count) do
    keys[i].Free;

  if aFreeSource then
    FreeAndNil(aSource);
end;

{----------------------------------------------------------------------------------------------------------------------}
class procedure TDispose.FreeValues<K, V>(var aSource: TDictionary<K, V>; const aFreeSource: boolean);
begin
  if not Assigned(aSource) then exit;

  var scope: TScope;

  var values := scope.Owns(TList<V>.Create(aSource.Values));

  aSource.Clear;

  for var i := 0 to Pred(values.Count) do
    values[i].Free;

  if aFreeSource then
    FreeAndNil(aSource);
end;

{ TCxAdapter }

{----------------------------------------------------------------------------------------------------------------------}
function TCxAdapter.From(const aSource: TStrings): TSequence<string>;
begin
  Result.fItems := if Assigned(aSource) then aSource.ToStringArray else nil;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCxAdapter.FromPairs<T>(const aSource: TStrings): TSequence<TPair<string, T>>;
begin
  var count := if Assigned(aSource) then aSource.Count else 0;

  SetLength(Result.fItems, count);

  for var i := 0 to Pred(count) do
    Result.fItems[i] := TPair<string, T>.Create(aSource.Strings[i], aSource.Objects[i] as T);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCxAdapter.FromPairs(const aSource: TStrings): TSequence<TPair<string, TObject>>;
begin
  var count := if Assigned(aSource) then aSource.Count else 0;

  SetLength(Result.fItems, count);

  for var i := 0 to Pred(count) do
    Result.fItems[i] := TPair<string, TObject>.Create(aSource.Strings[i], aSource.Objects[i]);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCxAdapter.From(const aSource: string): TSequence<char>;
begin
  var count := Length(aSource);

  var items: TArray<char>;
  SetLength(items, count);

  for var i := 1 to count do
    items[i - 1] := aSource[i];

  Result.Use(items);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCxAdapter.AsString(const aSource: TSpan<char>): string;
begin
  var count := aSource.Count;

  SetLength(Result, count);

  for var i := 0 to Pred(count) do
    Result[i + 1] := aSource[i];
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCxAdapter.ToSpan<T>(
  const aSource: TSlice<T>;
  const aStartIndex, aLength: integer): TSpan<T>;
begin
  Result := TCx.Span<T>(aSource, aStartIndex, aLength);
end;

{----------------------------------------------------------------------------------------------------------------------}
class constructor TCxAdapter.Create;
begin
  fInstance := TCxAdapter.Create;
end;

{----------------------------------------------------------------------------------------------------------------------}
constructor TCxAdapter.Create;
begin
  //
end;

{----------------------------------------------------------------------------------------------------------------------}
class destructor TCxAdapter.Destroy;
begin
  FreeAndNil(fInstance);
end;

{ TCollectEnumerable<T> }

{----------------------------------------------------------------------------------------------------------------------}
constructor TCollectEnumerable<T>.Create(const aCollect: TCollect<T>);
begin
  inherited Create;

  fCollect := aCollect;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollectEnumerable<T>.DoGetEnumerator: TEnumerator<T>;
begin
  Result := fCollect.GetEnumerator;
end;

{ TCollect<T> }

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.GetCount: integer;
begin
  Result := fItems.Count;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.GetFirst: T;
begin
  Result := fItems.FirstItem;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.GetLast: T;
begin
  Result := fItems.LastItem;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.GetIsEmpty: boolean;
begin
  Result := fItems.IsEmpty;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.GetItem(const aIndex: integer): T;
begin
  Result := fItems[aIndex];
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.ItemAt(const aIndex: integer): TOption<T>;
begin
  Result := fItems.ItemAt(aIndex);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.GetEnumerator: TSequenceEnumerator<T>;
begin
  Result := fItems.GetEnumerator;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.ToArray: TArray<T>;
begin
  Result := fItems.ToArray;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.ToList: TList<T>;
begin
  Result := fItems.ToList;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.ToEnumerable: TEnumerable<T>;
begin
  Result := fItems.ToEnumerable;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.ToIndex: TIndex<T>;
begin
  Result := fItems.ToIndex;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.ToSequence: TSequence<T>;
begin
  Result := fItems;
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TCollect<T>.Implicit(const aSource: array of T): TCollect<T>;
begin
  Result.fItems := aSource;
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TCollect<T>.Implicit(const aSource: TEnumerable<T>): TCollect<T>;
begin
  Result.fItems := aSource;
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TCollect<T>.Implicit(const aSource: TEnumerator<T>): TCollect<T>;
begin
  Result.fItems := aSource;
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TCollect<T>.Implicit(const aSource: TSequence<T>): TCollect<T>;
begin
  Result.fItems := aSource;
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TCollect<T>.Implicit(const aSource: TSpan<T>): TCollect<T>;
begin
  Result.fItems := aSource;
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TCollect<T>.Implicit(const aSource: TSlice<T>): TCollect<T>;
begin
  Result.fItems := aSource;
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TCollect<T>.Implicit(const aSource: TSource<T>): TCollect<T>;
begin
  Result.fItems := aSource.ToSequence;
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TCollect<T>.Implicit(const aSource: TCollect<T>): TArray<T>;
begin
  Result := aSource.fItems;
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TCollect<T>.Implicit(const aSource: TCollect<T>): TSequence<T>;
begin
  Result := aSource.fItems;
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TCollect<T>.Implicit(const aSource: TCollect<T>): TSpan<T>;
begin
  Result := aSource.fItems;
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TCollect<T>.Implicit(const aSource: TArray<T>): TCollect<T>;
begin
  Result.fItems := aSource;
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TCollect<T>.Implicit(const aSource: TCollect<T>): TSlice<T>;
begin
  Result := aSource.fItems;
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TCollect<T>.Implicit(const aSource: TCollect<T>): TSource<T>;
begin
  Result := aSource.fItems;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCollect<T>.From(const aSource: TSource<T>): TCollect<T>;
begin
  Result.fItems := aSource.ToSequence;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCollect<T>.From(const aSource: TSource<T>; const aIndices: array of integer): TCollect<T>;
begin
  Result.fItems := TCx.Sequence<T>(aSource, aIndices);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCollect<T>.From(const aSource: TSource<T>; const aStartIndex, aLength: integer): TCollect<T>;
begin
  Result.fItems := TCx.Sequence<T>(aSource, aStartIndex, aLength);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.GetLow: integer;
begin
  Result := fItems.Low;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.GetHigh: integer;
begin
  Result := fItems.High;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.GetHasItems: boolean;
begin
  Result := fItems.HasItems;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.All(const aPredicate: TConstPredicate<T>): boolean;
begin
  Result := TCx.All<T>(fItems, aPredicate);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.Any(const aPredicate: TConstPredicate<T>): boolean;
begin
  Result := TCx.Any<T>(fItems, aPredicate);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.BinarySearch(const aItem: T; const aComparer: IComparer<T>): integer;
begin
  Result := TCx.BinarySearch<T>(fItems, aItem, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.BinarySearchBy<K>(
  const aKey: K;
  const aKeySelector: TConstFunc<T, K>;
  const aComparer: IComparer<K>): integer;
begin
  Result := TCx.BinarySearchBy<T, K>(fItems, aKey, aKeySelector, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.Choose<R>(const aFunc: TConstFunc<T, TOption<R>>): TCollect<R>;
begin
  Result.fItems := TCx.Choose<T, R>(fItems, aFunc);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.Chunk(const aSize: integer): TSequence<TSpan<T>>;
begin
  Result := TCx.Chunk<T>(fItems, aSize);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.Combine<U,R>(
  const aOther: TSource<U>;
  const aPredicateMapper: TConstFunc<T,U,TOption<R>>
): TCollect<R>;
begin
  Result.fItems := TCx.Combine<T,U,R>(fItems, aOther, aPredicateMapper);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.Concat(const aSource: TSource<T>): TCollect<T>;
begin
  Result.fItems := TCx.Concat<T>(fItems, aSource);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.Contains(const aItem: T; const aComparer: IEqualityComparer<T>): boolean;
begin
  Result := TCx.Contains<T>(fItems, aItem, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.CountOf(const aItem: T; const aComparer: IEqualityComparer<T>): integer;
begin
  Result := TCx.CountOf<T>(fItems, aItem, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.CountWhere(const aPredicate: TConstPredicate<T>): integer;
begin
  Result := TCx.CountWhere<T>(fItems, aPredicate);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.Difference(const aSource: TSource<T>; const aComparer: IEqualityComparer<T>): TCollect<T>;
begin
  Result.fItems := TCx.Difference<T>(fItems, aSource, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.Distinct(const aComparer: IEqualityComparer<T>): TCollect<T>;
begin
  Result.fItems := TCx.Distinct<T>(fItems, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.DistinctBy<K>(const aKeySelector: TConstFunc<T, K>; const aComparer: IEqualityComparer<K>): TCollect<T>;
begin
  Result.fItems := TCx.DistinctBy<T, K>(fItems, aKeySelector, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.EndsWith(const aPattern: TSpan<T>; const aComparer: IEqualityComparer<T>): boolean;
begin
  Result := TCx.EndsWith<T>(fItems, aPattern, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.Evaluate<R>(const aFunc: TConstFunc<TIndex<T>, R>): R;
begin
  Result := fItems.Evaluate<R>(aFunc);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.Find(const aPredicate: TConstPredicate<T>): TOption<T>;
begin
  Result := TCx.First<T>(fItems, aPredicate);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.FindIndex(const aPredicate: TConstPredicate<T>): integer;
begin
  Result := TCx.FindIndex<T>(fItems, aPredicate);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.FindLast(const aPredicate: TConstPredicate<T>): TOption<T>;
begin
  Result := TCx.Last<T>(fItems, aPredicate);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.FindLastIndex(const aPredicate: TConstPredicate<T>): integer;
begin
  Result := TCx.FindLastIndex<T>(fItems, aPredicate);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.First: TOption<T>;
begin
  Result := TCx.First<T>(fItems);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.FlatMap<R>(const aFunc: TConstFunc<T, TArray<R>>): TCollect<R>;
begin
  Result.fItems := TCx.FlatMap<T, R>(fItems, aFunc);
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TCollect<T>.ForEach(const aAction: TConstProc<T>);
begin
  TCx.ForEach<T>(fItems, aAction);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.IndexMap<R>(const aFunc: TConstFunc<TIndex<T>, integer, R>): TCollect<R>;
begin
  Result.fItems := TCx.IndexMap<T,R>(TIndex<T>.From(fItems.Share,0,Count),aFunc);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.IndexOf(const aItem: T; const aComparer: IEqualityComparer<T>): integer;
begin
  Result := TCx.IndexOf<T>(fItems, aItem, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.Intersect(const aSource: TSource<T>; const aComparer: IEqualityComparer<T>): TCollect<T>;
begin
  Result.fItems := TCx.Intersect<T>(fItems, aSource, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.Intersperse(const aSeparator: T): TCollect<T>;
begin
  Result.fItems := TCx.Intersperse<T>(fItems, aSeparator);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.IsSorted(const aComparer: IComparer<T>): boolean;
begin
  Result := TCx.IsSorted<T>(fItems, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.Last: TOption<T>;
begin
  Result := TCx.Last<T>(fItems);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.LastIndexOf(const aItem: T; const aComparer: IEqualityComparer<T>): integer;
begin
  Result := TCx.LastIndexOf<T>(fItems, aItem, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.Map<R>(const aFunc: TConstFunc<T, R>): TCollect<R>;
begin
  Result.fItems := TCx.Map<T, R>(fItems, aFunc);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.MaxBy<K>(const aKeySelector: TConstFunc<T, K>; const aComparer: IComparer<K>): TOption<T>;
begin
  Result := TCx.MaxBy<T, K>(fItems, aKeySelector, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.MaxValue(const aComparer: IComparer<T>): TOption<T>;
begin
  Result := TCx.MaxValue<T>(fItems, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.Merge(const aSource: TSource<T>; const aComparer: IComparer<T>): TCollect<T>;
begin
  Result.fItems := TCx.Merge<T>(fItems, aSource, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.MinBy<K>(const aKeySelector: TConstFunc<T, K>; const aComparer: IComparer<K>): TOption<T>;
begin
  Result := TCx.MinBy<T, K>(fItems, aKeySelector, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.MinValue(const aComparer: IComparer<T>): TOption<T>;
begin
  Result := TCx.MinValue<T>(fItems, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.None(const aPredicate: TConstPredicate<T>): boolean;
begin
  Result := TCx.None<T>(fItems, aPredicate);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.Pairwise<R>(const aFunc: TConstFunc<T, T, R>): TCollect<R>;
begin
  Result.fItems := TCx.Pairwise<T, R>(fItems, aFunc);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.Reduce<R>(const aSeed: R; const aFunc: TConstFunc<R, T, R>): R;
begin
  Result := TCx.Reduce<T, R>(fItems, aSeed, aFunc);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.Reduce(const aFunc: TConstFunc<T, T, T>): TOption<T>;
begin
  Result := TCx.Reduce<T>(fItems, aFunc);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.Reject(const aPredicate: TConstPredicate<T>): TCollect<T>;
begin
  Result.fItems := TCx.Reject<T>(fItems, aPredicate);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.Replace(const aOldValue, aNewValue: T; const aComparer: IEqualityComparer<T>): TCollect<T>;
begin
  Result.fItems := TCx.Replace<T>(fItems,aOldValue,aNewValue,aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.ReplaceIf(const aPredicate: TConstPredicate<T>; const aValue: T): TCollect<T>;
begin
  Result.fItems := TCx.ReplaceIf<T>(fItems,aPredicate,aValue);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.Reverse: TCollect<T>;
begin
  Result.fItems := TCx.Reverse<T>(fItems);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.Rotate(const aOffset: integer): TCollect<T>;
begin
  Result.fItems := TCx.Rotate<T>(fItems, aOffset);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.Sample(const aCount: integer): TCollect<T>;
begin
  Result.fItems := TCx.Sample<T>(fItems, aCount);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.Scan<R>(const aSeed: R; const aFunc: TConstFunc<R, T, R>): TCollect<R>;
begin
  Result.fItems := TCx.Scan<T, R>(fItems, aSeed, aFunc);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.Scan(const aFunc: TConstFunc<T, T, T>): TCollect<T>;
begin
  Result.fItems := TCx.Scan<T>(fItems, aFunc);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.Select(const aPredicate: TConstPredicate<T>): TCollect<T>;
begin
  Result.fItems := TCx.Select<T>(fItems, aPredicate);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.SequenceEqual(const aSource: TSource<T>; const aComparer: IEqualityComparer<T>): boolean;
begin
  Result := TCx.SequenceEqual<T>(fItems, aSource, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.Shuffle: TCollect<T>;
begin
  Result.fItems := TCx.Shuffle<T>(fItems);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.Single: TOption<T>;
begin
  Result := TCx.Single<T>(fItems);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.Single(const aPredicate: TConstPredicate<T>): TOption<T>;
begin
  Result := TCx.Single<T>(fItems, aPredicate);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.Skip(const aCount: integer): TCollect<T>;
begin
  Result.fItems := TCx.Skip<T>(fItems, aCount);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.SkipLast(const aCount: integer): TCollect<T>;
begin
  Result.fItems := TCx.SkipLast<T>(fItems, aCount);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.SkipWhile(const aPredicate: TConstPredicate<T>): TCollect<T>;
begin
  Result.fItems := TCx.SkipWhile<T>(fItems, aPredicate);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.Sort(const aComparer: IComparer<T>): TCollect<T>;
begin
  Result.fItems := TCx.Sort<T>(fItems, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.SortBy<K>(const aKeySelector: TConstFunc<T,K>; const aComparer: IComparer<K>): TCollect<T>;
begin
  Result.fItems := TCx.SortBy<T,K>(fItems,aKeySelector,aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.StableSort(const aComparer: IComparer<T>): TCollect<T>;
begin
  Result.fItems := TCx.StableSort<T>(fItems, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.StartsWith(const aPattern: TSpan<T>; const aComparer: IEqualityComparer<T>): boolean;
begin
  Result := TCx.StartsWith<T>(fItems, aPattern, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.Sub(const aStartIndex: integer; const aLength: integer): TCollect<T>;
begin
  Result.fItems := TCx.Sequence<T>(fItems, aStartIndex, aLength);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.Sub(const aIndices: array of integer): TCollect<T>;
begin
  Result.fItems := TCx.Sequence<T>(fItems, aIndices);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.SymmetricDifference(const aSource: TSource<T>; const aComparer: IEqualityComparer<T>): TCollect<T>;
begin
  Result.fItems := TCx.SymmetricDifference<T>(fItems, aSource, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.Take(const aCount: integer): TCollect<T>;
begin
  Result.fItems := TCx.Take<T>(fItems, aCount);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.TakeLast(const aCount: integer): TCollect<T>;
begin
  Result.fItems := TCx.TakeLast<T>(fItems, aCount);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.TakeWhile(const aPredicate: TConstPredicate<T>): TCollect<T>;
begin
  Result.fItems := TCx.TakeWhile<T>(fItems, aPredicate);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.Transform<R>(const aFunc: TConstFunc<TIndex<T>, TIndex<R>>): TCollect<R>;
begin
  Result.fItems := fItems.Transform<R>(aFunc);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.SequenceTransform<R>(const aFunc: TConstFunc<TIndex<T>, TIndex<R>>): TCollect<R>;
begin
  Result.fItems := fItems.SequenceTransform<R>(aFunc);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.Union(const aSource: TSource<T>; const aComparer: IEqualityComparer<T>): TCollect<T>;
begin
  Result.fItems := TCx.Union<T>(fItems, aSource, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.Window(const aSize: integer; const aStep: integer; const aPartial: boolean): TSequence<TSpan<T>>;
begin
  Result := TCx.Window<T>(fItems, aSize, aStep, aPartial);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCollect<T>.Zip<U, R>(const aSecond: TSource<U>; const aFunc: TConstFunc<T, U, R>): TCollect<R>;
begin
  Result.fItems := TCx.Zip<T, U, R>(fItems, aSecond, aFunc);
end;

{ TCx }

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.CreateIndices(const aCount: integer): TInts;
begin
  SetLength(Result, aCount);

  for var i := 0 to Pred(aCount) do
    Result[i] := i;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Interpolate(const aLow, aHigh: double; const aIndex, aCount: integer): double;
begin
  if aIndex = 0 then exit(aLow);

  if aIndex = Pred(aCount) then exit(aHigh);

  var fraction : double := aIndex / Pred(aCount);

  if (aLow < 0) and (aHigh > 0) then
    Result := (1 - fraction) * aLow + fraction * aHigh
  else
    Result := aLow + fraction * (aHigh - aLow);
end;

{----------------------------------------------------------------------------------------------------------------------}
class procedure TCx.ShuffleItems<T>(var aItems: TArray<T>);
begin
  for var i := High(aItems) downto 1 do
  begin
    var idx := System.Random(Succ(i));

    if idx <> i then
      TLx.Swap<T>(aItems[i], aItems[idx]);
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
class procedure TCx.NormaliseRange(const aCount: integer; var aStartIndex, aLength: integer);
begin
  if aStartIndex < 0 then
    aStartIndex := Max(0, aCount + aStartIndex)
  else
    aStartIndex := Min(aStartIndex, aCount);

  aLength := Max(0, Min(aLength, aCount - aStartIndex));
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.NormaliseOffset(const aCount, aOffset: integer): integer;
begin
  Result := aOffset mod aCount;

  if Result < 0 then
    Inc(Result, aCount);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.SortIndicesBy<T,K>(
  const aSource: TSource<T>;
  const aKeySelector: TConstFunc<T,K>;
  const aComparer: IComparer<K>): TArray<integer>;
begin
  Ensure.IsTrue(Assigned(aKeySelector),'Key selector is nil');

  if aSource.IsEmpty then
  begin
    Result := nil;
    exit;
  end;

  var keys: TArray<K>;
  SetLength(keys,aSource.Count);

  for var i := aSource.Low to aSource.High do
    keys[i] := aKeySelector(aSource[i]);

  var indices := CreateIndices(aSource.Count);

  if aSource.Count > 1 then
  begin
    var comparer := TLx.Ensure<K>(aComparer);

    TArray.Sort<integer>(
      indices,
      TComparer<integer>.Construct(
        function(const aLeft, aRight: integer): integer
        begin
          Result := comparer.Compare(keys[aLeft],keys[aRight]);

          if Result = 0 then
            Result := aLeft - aRight;
        end));
  end;

  Result := indices;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.IsWorse<T>(
  const aLeft, aRight: TSelectionEntry<T>;
  const aDescending: boolean;
  const aComparer: IComparer<T>): boolean;
begin
  var comparison := aComparer.Compare(aLeft.Item, aRight.Item);

  if comparison = 0 then
    exit(aLeft.Index > aRight.Index);

  if aDescending then
    Result := comparison < 0
  else
    Result := comparison > 0;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.IsWorseBy<T, K>(
  const aLeft, aRight: TKeyedSelectionEntry<T, K>;
  const aDescending: boolean;
  const aComparer: IComparer<K>): boolean;
begin
  var comparison := aComparer.Compare(aLeft.Key, aRight.Key);

  if comparison = 0 then
    exit(aLeft.Index > aRight.Index);

  if aDescending then
    Result := comparison < 0
  else
    Result := comparison > 0;
end;

{----------------------------------------------------------------------------------------------------------------------}
class procedure TCx.SiftDown<T>(
  var aHeap: TArray<TSelectionEntry<T>>;
  const aHeapCount: integer;
  const aIndex: integer;
  const aDescending: boolean;
  const aComparer: IComparer<T>);
begin
  var index := aIndex;
  var entry := aHeap[index];

  while index < aHeapCount div 2 do
  begin
    var child := index * 2 + 1;
    var right := Succ(child);

    if right < aHeapCount then
      if IsWorse<T>(
        aHeap[right], aHeap[child],
        aDescending, aComparer) then
        child := right;

    if not IsWorse<T>(
      aHeap[child], entry,
      aDescending, aComparer) then
      break;

    aHeap[index] := aHeap[child];
    index := child;
  end;

  aHeap[index] := entry;
end;

{----------------------------------------------------------------------------------------------------------------------}
class procedure TCx.SiftDownBy<T, K>(
  var aHeap: TArray<TKeyedSelectionEntry<T, K>>;
  const aHeapCount: integer;
  const aIndex: integer;
  const aDescending: boolean;
  const aComparer: IComparer<K>);
begin
  var index := aIndex;
  var entry := aHeap[index];

  while index < aHeapCount div 2 do
  begin
    var child := index * 2 + 1;
    var right := Succ(child);

    if right < aHeapCount then
      if IsWorseBy<T, K>(
        aHeap[right], aHeap[child],
        aDescending, aComparer) then
        child := right;

    if not IsWorseBy<T, K>(
      aHeap[child], entry,
      aDescending, aComparer) then
      break;

    aHeap[index] := aHeap[child];
    index := child;
  end;

  aHeap[index] := entry;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.SelectN<T>(
  const aSource: TSource<T>;
  const aCount: integer;
  const aDescending: boolean;
  const aComparer: IComparer<T>): TSequence<T>;
begin
  Ensure.IsTrue(aCount >= 0, 'Count must be nonnegative');

  var count := aSource.Count;
  var limit := aCount;

  if limit > count then
    limit := count;

  if limit = 0 then
  begin
    Result.Use(nil);
    exit;
  end;

  var comparer := TLx.Ensure<T>(aComparer);

  // Allocate bounded candidate storage.

  var heap: TArray<TSelectionEntry<T>>;
  SetLength(heap, limit);

  var heapCount := limit;

  // Populate the initial candidate set.

  for var i := 0 to Pred(limit) do
  begin
    heap[i].Item := aSource[i];
    heap[i].Index := i;
  end;

  // Construct the heap in linear time.

  for var i := Pred(heapCount div 2) downto 0 do
    SiftDown<T>(
      heap, heapCount, i,
      aDescending, comparer);

  // Examine the remaining source elements.

  for var i := limit to Pred(count) do
  begin
    var entry: TSelectionEntry<T>;

    entry.Item := aSource[i];
    entry.Index := i;

    if IsWorse<T>(
      heap[0], entry,
      aDescending, comparer) then
    begin
      heap[0] := entry;

      SiftDown<T>(
        heap, heapCount, 0,
        aDescending, comparer);
    end;
  end;

  // Materialise the selected elements in ranked order.

  var items: TArray<T>;
  SetLength(items, limit);

  for var i := Pred(limit) downto 0 do
  begin
    items[i] := heap[0].Item;

    Dec(heapCount);

    if heapCount > 0 then
    begin
      heap[0] := heap[heapCount];

      SiftDown<T>(
        heap, heapCount, 0,
        aDescending, comparer);
    end;
  end;

  Result.Use(items);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.SelectNBy<T, K>(
  const aSource: TSource<T>;
  const aCount: integer;
  const aKeySelector: TConstFunc<T, K>;
  const aDescending: boolean;
  const aComparer: IComparer<K>): TSequence<T>;
begin
  Ensure.IsTrue(aCount >= 0, 'Count must be nonnegative');
  Ensure.IsTrue(Assigned(aKeySelector), 'KeySelector is nil');

  var count := aSource.Count;
  var limit := aCount;

  if limit > count then
    limit := count;

  if limit = 0 then
  begin
    Result.Use(nil);
    exit;
  end;

  var comparer := TLx.Ensure<K>(aComparer);

  // Allocate bounded candidate storage.

  var heap: TArray<TKeyedSelectionEntry<T, K>>;
  SetLength(heap, limit);

  var heapCount := limit;

  // Populate the initial candidate set,
  // projecting each element exactly once.

  for var i := 0 to Pred(limit) do
  begin
    var item := aSource[i];

    heap[i].Item := item;
    heap[i].Key := aKeySelector(item);
    heap[i].Index := i;
  end;

  // Construct the heap in linear time.

  for var i := Pred(heapCount div 2) downto 0 do
    SiftDownBy<T, K>(
      heap, heapCount, i,
      aDescending, comparer);

  // Examine the remaining source elements.

  for var i := limit to Pred(count) do
  begin
    var entry: TKeyedSelectionEntry<T, K>;

    entry.Item := aSource[i];
    entry.Key := aKeySelector(entry.Item);
    entry.Index := i;

    if IsWorseBy<T, K>(
      heap[0], entry,
      aDescending, comparer) then
    begin
      heap[0] := entry;

      SiftDownBy<T, K>(
        heap, heapCount, 0,
        aDescending, comparer);
    end;
  end;

  // Materialise the original elements in projected-key order.

  var items: TArray<T>;
  SetLength(items, limit);

  for var i := Pred(limit) downto 0 do
  begin
    items[i] := heap[0].Item;

    Dec(heapCount);

    if heapCount > 0 then
    begin
      heap[0] := heap[heapCount];

      SiftDownBy<T, K>(
        heap, heapCount, 0,
        aDescending, comparer);
    end;
  end;

  Result.Use(items);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.AdjacentFind<T>(const aSource: TSource<T>; const aComparer: IEqualityComparer<T>): integer;
begin
  var count := aSource.Count;
  if count < 2 then exit(-1);

  var comparer := TLx.Ensure<T>(aComparer);
  var previous := aSource[0];

  for var i := 1 to Pred(count) do
  begin
    var item := aSource[i];

    if comparer.Equals(previous, item) then
      exit(Pred(i));

    previous := item;
  end;

  Result := -1;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.AdjacentFind<T>(const aSource: TSource<T>; const aPredicate: TConstPredicate<T,T>): integer;
begin
  Ensure.IsTrue(Assigned(aPredicate), 'Predicate is nil');

  var count := aSource.Count;
  if count < 2 then exit(-1);

  var previous := aSource[0];

  for var i := 1 to Pred(count) do
  begin
    var item := aSource[i];

    if aPredicate(previous, item) then
      exit(Pred(i));

    previous := item;
  end;

  Result := -1;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.AggregateBy<T, K, R>(
  const aSource: TSource<T>;
  const aKeySelector: TConstFunc<T, K>;
  const aSeed: R;
  const aFunc: TConstFunc<R, T, R>;
  const aComparer: IEqualityComparer<K>
): TDictionary<K, R>;
begin
  Ensure.IsTrue(Assigned(aKeySelector), 'KeySelector is nil');
  Ensure.IsTrue(Assigned(aFunc), 'Reducer is nil');

  var scope: TScope;

  var aggregates := scope.Owns(TDictionary<K, R>.Create(TLx.Ensure<K>(aComparer)));

  for var i := 0 to Pred(aSource.Count) do
  begin
    var item := aSource[i];
    var key := aKeySelector(item);
    var accumulator: R;

    if not aggregates.TryGetValue(key, accumulator) then
      accumulator := aSeed;

    aggregates.AddOrSetValue(key, aFunc(accumulator, item));
  end;

  Result := scope.Release(aggregates);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.AggregateBy<T, K, R>(
  const aSource: TSource<T>;
  const aKeySelector: TConstFunc<T, K>;
  const aSeedFactory: TConstFunc<K, R>;
  const aFunc: TConstFunc<R, T, R>;
  const aComparer: IEqualityComparer<K>
): TDictionary<K, R>;
begin
  Ensure.IsTrue(Assigned(aKeySelector), 'KeySelector is nil');
  Ensure.IsTrue(Assigned(aSeedFactory), 'SeedFactory is nil');
  Ensure.IsTrue(Assigned(aFunc), 'Reducer is nil');

  var scope: TScope;

  var aggregates := scope.Owns(TDictionary<K, R>.Create(TLx.Ensure<K>(aComparer)));

  for var i := 0 to Pred(aSource.Count) do
  begin
    var item := aSource[i];
    var key := aKeySelector(item);
    var accumulator: R;

    if not aggregates.TryGetValue(key, accumulator) then
      accumulator := aSeedFactory(key);

    aggregates.AddOrSetValue(key, aFunc(accumulator, item));
  end;

  Result := scope.Release(aggregates);
end;


{----------------------------------------------------------------------------------------------------------------------}
class function TCx.All<T>(const aSource: TSource<T>; const aPredicate: TConstPredicate<T>): boolean;
begin
  Ensure.IsTrue(Assigned(aPredicate), 'Predicate is nil');

  for var i := 0 to Pred(aSource.Count) do
    if not aPredicate(aSource[i]) then
      exit(false);

  Result := true;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.All<T>(const aSource: array of T; const aPredicate: TConstPredicate<T>): boolean;
begin
  Ensure.IsTrue(Assigned(aPredicate), 'Predicate is nil');

  for var i := 0 to High(aSource) do
    if not aPredicate(aSource[i]) then
      exit(false);

  Result := true;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Any<T>(const aSource: TSource<T>; const aPredicate: TConstPredicate<T>): boolean;
begin
  Ensure.IsTrue(Assigned(aPredicate), 'Predicate is nil');

  for var i := 0 to Pred(aSource.Count) do
    if aPredicate(aSource[i]) then
      exit(true);

  Result := false;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Any<T>(const aSource: array of T; const aPredicate: TConstPredicate<T>): boolean;
begin
  Ensure.IsTrue(Assigned(aPredicate), 'Predicate is nil');

  for var i := 0 to High(aSource) do
    if aPredicate(aSource[i]) then
      exit(true);

  Result := false;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.AntiJoin<T,U,K>(
  const aSource: TSource<T>;
  const aOther: TSource<U>;
  const aKeySelector: TConstFunc<T,K>;
  const aOtherKeySelector: TConstFunc<U,K>;
  const aComparer: IEqualityComparer<K>): TSequence<T>;
begin
  Ensure.IsTrue(Assigned(aKeySelector), 'KeySelector is nil')
        .IsTrue(Assigned(aOtherKeySelector), 'OtherKeySelector is nil');

  var count := aSource.Count;
  var otherCount := aOther.Count;

  if count = 0 then
  begin
    Result.Use(nil);
    exit;
  end;

  if otherCount = 0 then
  begin
    Result.Use(aSource.ToArray);
    exit;
  end;

  var scope: TScope;

  var keys := scope.Owns(TDictionary<K,byte>.Create(TLx.Ensure<K>(aComparer)));

  for var i := 0 to Pred(otherCount) do
    keys.TryAdd(aOtherKeySelector(aOther[i]), 0);

  var items: TArray<T>;
  SetLength(items, count);

  var index := 0;

  for var i := 0 to Pred(count) do
  begin
    var item := aSource[i];

    if not keys.ContainsKey(aKeySelector(item)) then
    begin
      items[index] := item;
      Inc(index);
    end;
  end;

  SetLength(items, index);

  Result.Use(items);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Average(const aSource: TSource<integer>): TOption<double>;
begin
  if aSource.IsEmpty then
    Result.SetNone
  else
    Result.SetSome(Sum(aSource) / aSource.Count);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Average(const aSource: array of integer): TOption<double>;
begin
  if Length(aSource) = 0 then
    Result.SetNone
  else
    Result.SetSome(Sum(aSource) / Length(aSource));
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Average(const aSource: TSource<double>): TOption<double>;
begin
  if aSource.IsEmpty then
    Result.SetNone
  else
    Result.SetSome(Sum(aSource) / aSource.Count);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Average(const aSource: array of double): TOption<double>;
begin
  if Length(aSource) = 0 then
    Result.SetNone
  else
    Result.SetSome(Sum(aSource) / Length(aSource));
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.BinarySearch<T>(const aSource: TSource<T>; const aItem: T; const aComparer: IComparer<T>): integer;
begin
  var count := aSource.Count;

  if count = 0 then exit(-1);

  var comparer := TLx.Ensure<T>(aComparer);
  var index := LowerBound<T>(aSource, aItem, comparer);

  if index = count then exit(-1);

  if comparer.Compare(aSource[index], aItem) = 0 then
    Result := index
  else
    Result := -1;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.BinarySearchBy<T, K>(
  const aSource: TSource<T>;
  const aKey: K;
  const aKeySelector: TConstFunc<T, K>;
  const aComparer: IComparer<K>): integer;
begin
  Ensure.IsTrue(Assigned(aKeySelector), 'KeySelector is nil');

  var count := aSource.Count;

  if count = 0 then exit(-1);

  var comparer := TLx.Ensure<K>(aComparer);
  var index := LowerBoundBy<T, K>(aSource, aKey, aKeySelector, comparer);

  if index = count then exit(-1);

  if comparer.Compare(aKeySelector(aSource[index]), aKey) = 0 then
    Result := index
  else
    Result := -1;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.BottomN<T>(
  const aSource: TSource<T>;
  const aCount: integer;
  const aComparer: IComparer<T>): TSequence<T>;
begin
  Result := SelectN<T>(aSource, aCount, false, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.BottomNBy<T, K>(
  const aSource: TSource<T>;
  const aCount: integer;
  const aKeySelector: TConstFunc<T, K>;
  const aComparer: IComparer<K>): TSequence<T>;
begin
  Result := SelectNBy<T, K>(aSource, aCount, aKeySelector, false, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Cast<T, R>(const aSource: TSource<T>): TSequence<R>;
begin
  SetLength(Result.fItems, aSource.Count);

  for var i := 0 to Pred(aSource.Count) do
    Result.fItems[i] := aSource[i] as R;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Choose<T, R>(const aSource: TSource<T>; const aFunc: TConstFunc<T, TOption<R>>): TSequence<R>;
begin
  Ensure.IsTrue(Assigned(aFunc), 'Projection is nil');

  SetLength(Result.fItems, aSource.Count);

  var count := 0;

  for var i := 0 to Pred(aSource.Count) do
  begin
    var item := aFunc(aSource[i]);

    if item.IsSome then
    begin
      Result.fItems[count] := item.Value;
      Inc(count);
    end;
  end;

  SetLength(Result.fItems, count);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Choose<T, R>(const aSource: array of T; const aFunc: TConstFunc<T, TOption<R>>): TSequence<R>;
begin
  Ensure.IsTrue(Assigned(aFunc), 'Projection is nil');

  SetLength(Result.fItems, Length(aSource));

  var count := 0;

  for var i := 0 to High(aSource) do
  begin
    var item := aFunc(aSource[i]);

    if item.IsSome then
    begin
      Result.fItems[count] := item.Value;
      Inc(count);
    end;
  end;

  SetLength(Result.fItems, count);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Chunk<T>(const aSource: TSpan<T>; const aSize: integer): TSequence<TSpan<T>>;
begin
  Ensure.IsTrue(aSize > 0, 'Chunk size must be positive');

  Result := Window<T>(aSource, aSize, aSize, True);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Combine<T,U,R>(
  const aSource: TSource<T>;
  const aOther: TSource<U>;
  const aPredicateMapper: TConstFunc<T,U,TOption<R>>
): TSequence<R>;
begin
  Ensure.IsTrue(Assigned(aPredicateMapper), 'PredicateMapper is nil');

  var count := aSource.Count;
  var otherCount := aOther.Count;

  if (count = 0) or (otherCount = 0) then
  begin
    Result.Use(nil);
    exit;
  end;

  var scope: TScope;
  var items := scope.Owns(TList<R>.Create);

  for var i := 0 to Pred(count) do
  begin
    var item := aSource[i];

    for var j := 0 to Pred(otherCount) do
    begin
      var mapped := aPredicateMapper(item, aOther[j]);

      if mapped.IsSome then
        items.Add(mapped.Value);
    end;
  end;

  Result.Use(items.ToArray);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.CommonPrefixLength<T>(
  const aFirst, aSecond: TSource<T>;
  const aComparer: IEqualityComparer<T>): integer;
begin
  var count := aFirst.Count;

  if aSecond.Count < count then
    count := aSecond.Count;

  if count = 0 then exit(0);

  var comparer := TLx.Ensure<T>(aComparer);

  for var i := 0 to Pred(count) do
    if not comparer.Equals(aFirst[i], aSecond[i]) then
      exit(i);

  Result := count;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.CommonSuffixLength<T>(
  const aFirst, aSecond: TSource<T>;
  const aComparer: IEqualityComparer<T>): integer;
begin
  var firstCount := aFirst.Count;
  var secondCount := aSecond.Count;
  var count := firstCount;

  if secondCount < count then
    count := secondCount;

  if count = 0 then exit(0);

  var comparer := TLx.Ensure<T>(aComparer);

  var firstHigh := Pred(firstCount);
  var secondHigh := Pred(secondCount);

  for var i := 0 to Pred(count) do
    if not comparer.Equals(aFirst[firstHigh - i], aSecond[secondHigh - i]) then
      exit(i);

  Result := count;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Concat<T>(const aFirst, aSecond: TSource<T>): TSequence<T>;
begin
  var firstCount := aFirst.Count;
  var secondCount := aSecond.Count;

  Ensure.IsTrue(Int64(firstCount) + secondCount <= MaxInt, 'Combined count exceeds maximum supported count');

  SetLength(Result.fItems, firstCount + secondCount);

  for var i := 0 to Pred(firstCount) do
    Result.fItems[i] := aFirst[i];

  for var i := 0 to Pred(secondCount) do
    Result.fItems[firstCount + i] := aSecond[i];
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Concat<T>(const aFirst: TSource<T>; const aSecond: array of T): TSequence<T>;
begin
  var firstCount := aFirst.Count;
  var secondCount := Length(aSecond);

  Ensure.IsTrue(Int64(firstCount) + secondCount <= MaxInt, 'Combined count exceeds maximum supported count');

  SetLength(Result.fItems, firstCount + secondCount);

  for var i := 0 to Pred(firstCount) do
    Result.fItems[i] := aFirst[i];

  for var i := 0 to Pred(secondCount) do
    Result.fItems[firstCount + i] := aSecond[i];
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Concat<T>(const aFirst: array of T; const aSecond: TSource<T>): TSequence<T>;
begin
  var firstCount := Length(aFirst);
  var secondCount := aSecond.Count;

  Ensure.IsTrue(Int64(firstCount) + secondCount <= MaxInt, 'Combined count exceeds maximum supported count');

  SetLength(Result.fItems, firstCount + secondCount);

  for var i := 0 to Pred(firstCount) do
    Result.fItems[i] := aFirst[i];

  for var i := 0 to Pred(secondCount) do
    Result.fItems[firstCount + i] := aSecond[i];
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Contains<T>(const aSource: TSource<T>; const aItem: T; const aComparer: IEqualityComparer<T>): boolean;
begin
  Result := IndexOf<T>(aSource, aItem, aComparer) <> -1;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Contains<T>(const aSource: array of T; const aItem: T; const aComparer: IEqualityComparer<T>): boolean;
begin
  Result := IndexOf<T>(aSource, aItem, aComparer) <> -1;
end;

{----------------------------------------------------------------------------------------------------------------------}
class procedure TCx.CopyFromIn<T>(const aDestination: TSlice<T>; const aSource: TSource<T>);
begin
  Ensure.IsTrue(aDestination.Count = aSource.Count, 'Source and destination counts must match');

  if aDestination.IsEmpty then exit;

  var sameStorage := False;

  if aDestination.fSource = aSource.fSource then
  begin
    if aSource.fSource = idxArray then
      sameStorage := Pointer(aDestination.fArray) = Pointer(aSource.fArray)
    else
      sameStorage := aDestination.fList = aSource.fList;
  end;

  if sameStorage then
  begin
    if aDestination.fSourceLow = aSource.fSourceLow then exit;

    if aDestination.fSourceLow > aSource.fSourceLow then
    begin
      for var i := aSource.High downto aSource.Low do
        aDestination[i] := aSource[i];

      exit;
    end;
  end;

  for var i := aSource.Low to aSource.High do
    aDestination[i] := aSource[i];
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.CountBy<T, K>(
  const aSource: TSource<T>;
  const aKeySelector: TConstFunc<T, K>;
  const aComparer: IEqualityComparer<K>
  ): TDictionary<K, integer>;
begin
  Ensure.IsTrue(Assigned(aKeySelector), 'KeySelector is nil');

  var scope: TScope;
  var counts := scope.Owns(TDictionary<K, integer>.Create(TLx.Ensure<K>(aComparer)));

  for var i := 0 to Pred(aSource.Count) do
  begin
    var item := aSource[i];
    var key := aKeySelector(item);
    var count: integer;

    if counts.TryGetValue(key, count) then
      counts[key] := Succ(count)
    else
      counts.Add(key, 1);
  end;

  Result := scope.Release(counts);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.CountOf<T>(const aSource: TSource<T>; const aItem: T; const aComparer: IEqualityComparer<T>): integer;
begin
  Result := 0;

  if aSource.IsEmpty then exit;

  var comparer := TLx.Ensure<T>(aComparer);

  for var i := aSource.Low to aSource.High do
    if comparer.Equals(aSource[i], aItem) then
      Inc(Result);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.CountWhere<T>(const aSource: TSource<T>; const aPredicate: TConstPredicate<T>): integer;
begin
  Ensure.IsTrue(Assigned(aPredicate), 'Predicate is nil');

  Result := 0;

  for var i := aSource.Low to aSource.High do
    if aPredicate(aSource[i]) then
      Inc(Result);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.CrossJoin<T,U,R>(
  const aSource: TSource<T>;
  const aOther: TSource<U>;
  const aResultSelector: TConstFunc<T,U,R>): TSequence<R>;
begin
  Ensure.IsTrue(Assigned(aResultSelector), 'ResultSelector is nil');

  var count := aSource.Count;
  var otherCount := aOther.Count;

  if (count = 0) or (otherCount = 0) then
  begin
    Result.Use(nil);
    exit;
  end;

  var total := Int64(count) * otherCount;

  Ensure.IsTrue(total <= MaxInt, 'Result count exceeds MaxInt');

  var items: TArray<R>;
  SetLength(items, integer(total));

  var index := 0;

  for var i := 0 to Pred(count) do
  begin
    var item := aSource[i];

    for var j := 0 to Pred(otherCount) do
    begin
      items[index] := aResultSelector(item, aOther[j]);
      Inc(index);
    end;
  end;

  Result.Use(items);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Cycle<T>(const aSource: TSource<T>; const aCount: integer): TSequence<T>;
begin
  Ensure.IsTrue(aCount >= 0, 'Invalid count error')
        .IsTrue((aCount = 0) or aSource.HasItems, 'Empty source error');

  SetLength(Result.fItems, aCount);

  var count := aSource.Count;
  var idx := 0;

  for var i := 0 to Pred(aCount) do
  begin
    Result.fItems[i] := aSource[idx];

    Inc(idx);

    if idx = count then
      idx := 0;
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Cycle<T>(const aSource: array of T; const aCount: integer): TSequence<T>;
begin
  Ensure.IsTrue(aCount >= 0, 'Invalid count error')
        .IsTrue((aCount = 0) or (Length(aSource) > 0), 'Empty source error');

  SetLength(Result.fItems, aCount);

  var count := Length(aSource);
  var idx := 0;

  for var i := 0 to Pred(aCount) do
  begin
    Result.fItems[i] := aSource[idx];

    Inc(idx);

    if idx = count then
      idx := 0;
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Difference<T>(
  const aFirst, aSecond: TSource<T>;
  const aComparer: IEqualityComparer<T>): TSequence<T>;
begin
  var firstCount := aFirst.Count;
  var secondCount := aSecond.Count;

  SetLength(Result.fItems, firstCount);

  if firstCount = 0 then exit;

  var scope: TScope;
  var seen := scope.Owns(TDictionary<T, Byte>.Create(TLx.Ensure<T>(aComparer)));

  for var i := 0 to Pred(secondCount) do
    seen.TryAdd(aSecond[i], 0);

  var count := 0;

  for var i := 0 to Pred(firstCount) do
  begin
    var item := aFirst[i];

    if seen.TryAdd(item, 0) then
    begin
      Result.fItems[count] := item;
      Inc(count);
    end;
  end;

  SetLength(Result.fItems, count);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Difference<T>(
  const aFirst: TSource<T>;
  const aSecond: array of T;
  const aComparer: IEqualityComparer<T>): TSequence<T>;
begin
  var firstCount := aFirst.Count;
  var secondCount := Length(aSecond);

  SetLength(Result.fItems, firstCount);

  if firstCount = 0 then exit;

  var scope: TScope;
  var seen := scope.Owns(TDictionary<T, Byte>.Create(TLx.Ensure<T>(aComparer)));

  for var i := 0 to Pred(secondCount) do
    seen.TryAdd(aSecond[i], 0);

  var count := 0;

  for var i := 0 to Pred(firstCount) do
  begin
    var item := aFirst[i];

    if seen.TryAdd(item, 0) then
    begin
      Result.fItems[count] := item;
      Inc(count);
    end;
  end;

  SetLength(Result.fItems, count);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Difference<T>(
  const aFirst: array of T;
  const aSecond: TSource<T>;
  const aComparer: IEqualityComparer<T>): TSequence<T>;
begin
  var firstCount := Length(aFirst);
  var secondCount := aSecond.Count;

  SetLength(Result.fItems, firstCount);

  if firstCount = 0 then exit;

  var scope: TScope;
  var seen := scope.Owns(TDictionary<T, Byte>.Create(TLx.Ensure<T>(aComparer)));

  for var i := 0 to Pred(secondCount) do
    seen.TryAdd(aSecond[i], 0);

  var count := 0;

  for var i := 0 to Pred(firstCount) do
  begin
    if seen.TryAdd(aFirst[i], 0) then
    begin
      Result.fItems[count] := aFirst[i];
      Inc(count);
    end;
  end;

  SetLength(Result.fItems, count);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.DifferenceBy<T, K>(
  const aFirst, aSecond: TSource<T>;
  const aKeySelector: TConstFunc<T, K>;
  const aComparer: IEqualityComparer<K>): TSequence<T>;
begin
  Ensure.IsTrue(Assigned(aKeySelector), 'KeySelector is nil');

  var firstCount := aFirst.Count;

  if firstCount = 0 then
  begin
    Result.Use(nil);
    exit;
  end;

  var scope: TScope;

  var keys := scope.Owns(TDictionary<K, byte>.Create(TLx.Ensure<K>(aComparer)));

  for var i := 0 to Pred(aSecond.Count) do
    keys.TryAdd(aKeySelector(aSecond[i]), 0);

  var items: TArray<T>;
  SetLength(items, firstCount);

  var count := 0;

  for var i := 0 to Pred(firstCount) do
  begin
    var item := aFirst[i];
    var key := aKeySelector(item);

    if keys.TryAdd(key, 0) then
    begin
      items[count] := item;
      Inc(count);
    end;
  end;

  SetLength(items, count);
  Result.Use(items);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Distinct<T>(const aSource: TSource<T>; const aComparer: IEqualityComparer<T>): TSequence<T>;
begin
  SetLength(Result.fItems, aSource.Count);

  if aSource.IsEmpty then exit;

  var scope: TScope;

  var seen := scope.Owns(TDictionary<T, Byte>.Create(TLx.Ensure<T>(aComparer)));

  var count := 0;

  for var i := 0 to Pred(aSource.Count) do
  begin
    var item := aSource[i];

    if seen.TryAdd(item, 0) then
    begin
      Result.fItems[count] := item;
      Inc(count);
    end;
  end;

  if count <> Length(Result.fItems) then
    SetLength(Result.fItems, count);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Distinct<T>(const aSource: array of T; const aComparer: IEqualityComparer<T>): TSequence<T>;
begin
  SetLength(Result.fItems, Length(aSource));

  if Length(aSource) = 0 then exit;

  var scope: TScope;

  var seen := scope.Owns(TDictionary<T, Byte>.Create(TLx.Ensure<T>(aComparer)));

  var count := 0;

  for var i := 0 to High(aSource) do
  begin
    if seen.TryAdd(aSource[i], 0) then
    begin
      Result.fItems[count] := aSource[i];
      Inc(count);
    end;
  end;

  if count <> Length(Result.fItems) then
    SetLength(Result.fItems, count);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.DistinctBy<T, K>(
  const aSource: TSource<T>;
  const aKeySelector: TConstFunc<T, K>;
  const aComparer: IEqualityComparer<K>): TSequence<T>;
begin
  Ensure.IsTrue(Assigned(aKeySelector), 'KeySelector is nil');

  SetLength(Result.fItems, aSource.Count);

  if aSource.IsEmpty then exit;

  var scope: TScope;

  var seen := scope.Owns(TDictionary<K, byte>.Create(TLx.Ensure<K>(aComparer)));

  var count := 0;

  for var i := 0 to Pred(aSource.Count) do
  begin
    var item := aSource[i];
    var key := aKeySelector(item);

    if seen.TryAdd(key, 0) then
    begin
      Result.fItems[count] := item;
      Inc(count);
    end;
  end;

  SetLength(Result.fItems, count);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.DistinctAdjacent<T>(const aSource: TSource<T>; const aComparer: IEqualityComparer<T>): TSequence<T>;
begin
  var count := aSource.Count;

  if count = 0 then
  begin
    Result.Use(nil);
    exit;
  end;

  var comparer := TLx.Ensure<T>(aComparer);

  var items: TArray<T>;
  SetLength(items, count);

  var previous := aSource[0];

  items[0] := previous;

  var index := 1;

  for var i := 1 to Pred(count) do
  begin
    var item := aSource[i];

    if not comparer.Equals(previous, item) then
    begin
      items[index] := item;
      Inc(index);
    end;

    previous := item;
  end;

  SetLength(items, index);

  Result.Use(items);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.DistinctAdjacentBy<T, K>(
  const aSource: TSource<T>;
  const aKeySelector: TConstFunc<T, K>;
  const aComparer: IEqualityComparer<K>): TSequence<T>;
begin
  Ensure.IsTrue(Assigned(aKeySelector), 'KeySelector is nil');

  var count := aSource.Count;

  if count = 0 then
  begin
    Result.Use(nil);
    exit;
  end;

  var comparer := TLx.Ensure<K>(aComparer);

  var items: TArray<T>;
  SetLength(items, count);

  var first := aSource[0];
  var previous := aKeySelector(first);

  items[0] := first;

  var index := 1;

  for var i := 1 to Pred(count) do
  begin
    var item := aSource[i];
    var key := aKeySelector(item);

    if not comparer.Equals(previous, key) then
    begin
      items[index] := item;
      Inc(index);
    end;

    previous := key;
  end;

  SetLength(items, index);

  Result.Use(items);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.EndsWith<T>(const aSource, aPattern: TSpan<T>; const aComparer: IEqualityComparer<T>): boolean;
begin
  if aPattern.IsEmpty then exit(true);

  if aPattern.Count > aSource.Count then exit(false);

  Result := SequenceEqual<T>(aSource.SubSpan(aSource.Count - aPattern.Count), aPattern, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.EqualRange<T>(
  const aSource: TSource<T>;
  const aValue: T;
  const aComparer: IComparer<T>): TIndexRange;
begin
  var comparer := TLx.Ensure<T>(aComparer);

  Result.Lower := TCx.LowerBound<T>(aSource, aValue, comparer);

  Result.Upper := TCx.UpperBound<T>(aSource, aValue, comparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Exclude<T>(const aSource, aOther: TSource<T>; const aComparer: IEqualityComparer<T>): TSequence<T>;
begin
  if aSource.IsEmpty then
  begin
    Result.Use(nil);
    exit;
  end;

  if aOther.IsEmpty then
  begin
    Result.Use(aSource.ToArray);
    exit;
  end;

  var scope: TScope;

  var excluded := scope.Owns(TDictionary<T, byte>.Create(TLx.Ensure<T>(aComparer)));

  for var i := 0 to Pred(aOther.Count) do
    excluded.TryAdd(aOther[i], 0);

  SetLength(Result.fItems, aSource.Count);

  var count := 0;

  for var i := 0 to Pred(aSource.Count) do
  begin
    var item := aSource[i];

    if not excluded.ContainsKey(item) then
    begin
      Result.fItems[count] := item;
      Inc(count);
    end;
  end;

  SetLength(Result.fItems, count);
end;

{----------------------------------------------------------------------------------------------------------------------}
class procedure TCx.FillIn<T>(const aSource: TSlice<T>; const aValue: T);
begin
  if aSource.IsEmpty then exit;

  var value := aValue;

  for var i := aSource.Low to aSource.High do
    aSource[i] := value;
end;

{----------------------------------------------------------------------------------------------------------------------}
class procedure TCx.FillWithIn<T>(const aSource: TSlice<T>; const aGenerator: TConstFunc<integer,T>);
begin
  Ensure.IsTrue(Assigned(aGenerator), 'Generator is nil');

  for var i := aSource.Low to aSource.High do
    aSource[i] := aGenerator(i);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.FindIndex<T>(const aSource: TSource<T>; const aPredicate: TConstPredicate<T>): integer;
begin
  Ensure.IsTrue(Assigned(aPredicate), 'Predicate is nil');

  for var i := 0 to Pred(aSource.Count) do
    if aPredicate(aSource[i]) then
      exit(i);

  Result := -1;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.FindIndex<T>(const aSource: array of T; const aPredicate: TConstPredicate<T>): integer;
begin
  Ensure.IsTrue(Assigned(aPredicate), 'Predicate is nil');

  for var i := 0 to High(aSource) do
    if aPredicate(aSource[i]) then
      exit(i);

  Result := -1;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.FindLastIndex<T>(const aSource: TSource<T>; const aPredicate: TConstPredicate<T>): integer;
begin
  Ensure.IsTrue(Assigned(aPredicate), 'Predicate is nil');

  for var i := Pred(aSource.Count) downto 0 do
    if aPredicate(aSource[i]) then
      exit(i);

  Result := -1;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.FindLastIndex<T>(const aSource: array of T; const aPredicate: TConstPredicate<T>): integer;
begin
  Ensure.IsTrue(Assigned(aPredicate), 'Predicate is nil');

  for var i := High(aSource) downto 0 do
    if aPredicate(aSource[i]) then
      exit(i);

  Result := -1;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.FindMap<T, R>(const aSource: TSource<T>; const aFunc: TConstFunc<T, TOption<R>>): TOption<R>;
begin
  Ensure.IsTrue(Assigned(aFunc), 'Projection is nil');

  for var i := 0 to Pred(aSource.Count) do
  begin
    Result := aFunc(aSource[i]);

    if Result.IsSome then exit;
  end;

  Result.SetNone;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.FindMap<T, R>(const aSource: array of T; const aFunc: TConstFunc<T, TOption<R>>): TOption<R>;
begin
  Ensure.IsTrue(Assigned(aFunc), 'Projection is nil');

  for var i := 0 to High(aSource) do
  begin
    Result := aFunc(aSource[i]);

    if Result.IsSome then exit;
  end;

  Result.SetNone;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.First<T>(const aSource: TSource<T>): TOption<T>;
begin
  if aSource.IsEmpty then
    Result.SetNone
  else
    Result.SetSome(aSource[0]);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.First<T>(const aSource: TSource<T>; const aPredicate: TConstPredicate<T>): TOption<T>;
begin
  Ensure.IsTrue(Assigned(aPredicate), 'Predicate is nil');

  for var i := 0 to Pred(aSource.Count) do
  begin
    var item := aSource[i];

    if aPredicate(item) then
    begin
      Result.SetSome(item);
      exit;
    end;
  end;

  Result.SetNone;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.First<T>(const aSource: array of T; const aPredicate: TConstPredicate<T>): TOption<T>;
begin
  Ensure.IsTrue(Assigned(aPredicate), 'Predicate is nil');

  for var i := 0 to High(aSource) do
  begin
    var item := aSource[i];

    if aPredicate(item) then
    begin
      Result.SetSome(item);
      exit;
    end;
  end;

  Result.SetNone;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.FlatMap<T, R>(const aSource: TSource<T>; const aFunc: TConstFunc<T, TArray<R>>): TSequence<R>;
begin
  Ensure.IsTrue(Assigned(aFunc), 'Projection is nil');

  SetLength(Result.fItems, 0);

  var count := 0;
  var capacity := 0;

  for var i := 0 to Pred(aSource.Count) do
  begin
    var items := aFunc(aSource[i]);
    var itemCount := Length(items);

    if itemCount = 0 then continue;

    var required := Int64(count) + itemCount;

    Ensure.IsTrue(required <= MaxInt, 'Combined count exceeds maximum supported count');

    if required > capacity then
    begin
      capacity := integer(Min(Int64(MaxInt), Max(required, Int64(capacity) * 2)));

      SetLength(Result.fItems, capacity);
    end;

    for var j := 0 to Pred(itemCount) do
      Result.fItems[count + j] := items[j];

    Inc(count, itemCount);
  end;

  SetLength(Result.fItems, count);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.FlatMap<T, R>(const aSource: array of T; const aFunc: TConstFunc<T, TArray<R>>): TSequence<R>;
begin
  Ensure.IsTrue(Assigned(aFunc), 'Projection is nil');

  SetLength(Result.fItems, 0);

  var count := 0;
  var capacity := 0;

  for var i := 0 to High(aSource) do
  begin
    var items := aFunc(aSource[i]);
    var itemCount := Length(items);

    if itemCount = 0 then continue;

    var required := Int64(count) + itemCount;

    Ensure.IsTrue(required <= MaxInt, 'Combined count exceeds maximum supported count');

    if required > capacity then
    begin
      capacity := integer(Min(Int64(MaxInt), Max(required, Int64(capacity) * 2)));

      SetLength(Result.fItems, capacity);
    end;

    for var j := 0 to Pred(itemCount) do
      Result.fItems[count + j] := items[j];

    Inc(count, itemCount);
  end;

  SetLength(Result.fItems, count);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Flatten<T>(const aSource: TSpan<TSpan<T>>): TSequence<T>;
begin
  var count: Int64 := 0;

  for var i := 0 to Pred(aSource.Count) do
    Inc(count, aSource[i].Count);

  Ensure.IsTrue(count <= MaxInt, 'Result count exceeds MaxInt');

  SetLength(Result.fItems, integer(count));

  var index := 0;

  for var i := 0 to Pred(aSource.Count) do
  begin
    var source := aSource[i];

    for var j := 0 to Pred(source.Count) do
    begin
      Result.fItems[index] := source[j];
      Inc(index);
    end;
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Flatten<T>(const aSource: array of TSpan<T>): TSequence<T>;
begin
  var count: Int64 := 0;

  for var i := 0 to High(aSource) do
    Inc(count, aSource[i].Count);

  Ensure.IsTrue(count <= MaxInt, 'Result count exceeds MaxInt');

  SetLength(Result.fItems, integer(count));

  var index := 0;

  for var i := 0 to High(aSource) do
  begin
    var source := aSource[i];

    for var j := 0 to Pred(source.Count) do
    begin
      Result.fItems[index] := source[j];
      Inc(index);
    end;
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
class procedure TCx.ForEach<T>(const aSource: TSource<T>; const aAction: TConstProc<T>);
begin
  Ensure.IsTrue(Assigned(aAction), 'Action is nil');

  for var i := 0 to Pred(aSource.Count) do
    aAction(aSource[i]);
end;

{----------------------------------------------------------------------------------------------------------------------}
class procedure TCx.ForEach<T>(const aSource: array of T; const aAction: TConstProc<T>);
begin
  Ensure.IsTrue(Assigned(aAction), 'Action is nil');

  for var i := 0 to High(aSource) do
    aAction(aSource[i]);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.FullJoin<T,U,K,R>(
  const aSource: TSource<T>;
  const aOther: TSource<U>;
  const aKeySelector: TConstFunc<T,K>;
  const aOtherKeySelector: TConstFunc<U,K>;
  const aResultSelector: TConstFunc<TOption<T>,TOption<U>,R>;
  const aComparer: IEqualityComparer<K>): TSequence<R>;
begin
  Ensure.IsTrue(Assigned(aKeySelector), 'KeySelector is nil')
        .IsTrue(Assigned(aOtherKeySelector), 'OtherKeySelector is nil')
        .IsTrue(Assigned(aResultSelector), 'ResultSelector is nil');

  var count := aSource.Count;
  var otherCount := aOther.Count;

  if (count = 0) and (otherCount = 0) then
  begin
    Result.Use(nil);
    exit;
  end;

  var scope: TScope;
  var comparer := TLx.Ensure<K>(aComparer);

  var lookup := scope.Owns(TObjectDictionary<K,TList<integer>>.Create([doOwnsValues], comparer));

  var matched: TArray<boolean>;
  SetLength(matched, otherCount);

  // Index the second source.

  for var i := 0 to Pred(otherCount) do
  begin
    var key := aOtherKeySelector(aOther[i]);
    var bucket: TList<integer>;

    if not lookup.TryGetValue(key, bucket) then
    begin
      bucket := TList<integer>.Create;

      try
        lookup.Add(key, bucket);
      except
        bucket.Free;
        raise;
      end;
    end;

    bucket.Add(i);
  end;

  var items := scope.Owns(TList<R>.Create);

  var left: TOption<T>;
  var right: TOption<U>;

  // Emit matching pairs and unmatched first-source elements.

  for var i := 0 to Pred(count) do
  begin
    var item := aSource[i];
    var key := aKeySelector(item);
    var bucket: TList<integer>;

    left.SetSome(item);

    if lookup.TryGetValue(key, bucket) then
    begin
      for var j := 0 to Pred(bucket.Count) do
      begin
        var index := bucket[j];

        matched[index] := true;
        right.SetSome(aOther[index]);

        items.Add(aResultSelector(left, right));
      end;
    end
    else
    begin
      right.SetNone;
      items.Add(aResultSelector(left, right));
    end;
  end;

  // Emit unmatched second-source elements.

  left.SetNone;

  for var i := 0 to Pred(otherCount) do
    if not matched[i] then
    begin
      right.SetSome(aOther[i]);
      items.Add(aResultSelector(left, right));
    end;

  Result.Use(items.ToArray);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.GroupAdjacent<T>(
  const aSource: TSpan<T>;
  const aComparer: IEqualityComparer<T>): TSequence<TSpan<T>>;
begin
  if aSource.IsEmpty then
  begin
    Result.fItems := nil;
    exit;
  end;

  var comparer := TLx.Ensure<T>(aComparer);

  var groups: TArray<TSpan<T>>;
  var capacity := Min(8,aSource.Count);
  SetLength(groups,capacity);

  var count := 0;
  var start := 0;
  var previous := aSource[0];

  for var i := 1 to aSource.High do
  begin
    var item := aSource[i];

    if not comparer.Equals(previous,item) then
    begin
      groups[count] := aSource.SubSpan(start,i - start);
      Inc(count);
      start := i;

      if count = capacity then
      begin
        if capacity > aSource.Count div 2 then
          capacity := aSource.Count
        else
          capacity := capacity * 2;

        SetLength(groups,capacity);
      end;
    end;

    previous := item;
  end;

  groups[count] := aSource.SubSpan(start,aSource.Count - start);
  Inc(count);

  SetLength(groups,count);

  Result.fItems := groups;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.GroupAdjacentBy<T,K>(
  const aSource: TSpan<T>;
  const aKeySelector: TConstFunc<T,K>;
  const aComparer: IEqualityComparer<K>): TSequence<TSpan<T>>;
begin
  Ensure.IsTrue(Assigned(aKeySelector),'Key selector is nil');

  if aSource.IsEmpty then
  begin
    Result.fItems := nil;
    exit;
  end;

  var comparer := TLx.Ensure<K>(aComparer);

  var groups: TArray<TSpan<T>>;
  var capacity := Min(8,aSource.Count);
  SetLength(groups,capacity);

  var count := 0;
  var start := 0;
  var previous := aKeySelector(aSource[0]);

  for var i := 1 to aSource.High do
  begin
    var key := aKeySelector(aSource[i]);

    if not comparer.Equals(previous,key) then
    begin
      groups[count] := aSource.SubSpan(start,i - start);
      Inc(count);
      start := i;

      if count = capacity then
      begin
        if capacity > aSource.Count div 2 then
          capacity := aSource.Count
        else
          capacity := capacity * 2;

        SetLength(groups,capacity);
      end;
    end;

    previous := key;
  end;

  groups[count] := aSource.SubSpan(start,aSource.Count - start);
  Inc(count);

  SetLength(groups,count);

  Result.fItems := groups;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.GroupBy<T, K>(
  const aSource: TSource<T>;
  const aKeySelector: TConstFunc<T, K>;
  const aComparer: IEqualityComparer<K>
): TObjectDictionary<K, TList<T>>;
begin
  Ensure.IsTrue(Assigned(aKeySelector), 'KeySelector is nil');

  var scope: TScope;

  var groups := scope.Owns(TObjectDictionary<K, TList<T>>.Create([doOwnsValues], TLx.Ensure<K>(aComparer)));

  for var i := 0 to Pred(aSource.Count) do
  begin
    var item := aSource[i];
    var key := aKeySelector(item);
    var bucket: TList<T>;

    if not groups.TryGetValue(key, bucket) then
    begin
      bucket := TList<T>.Create;

      try
        groups.Add(key, bucket);
      except
        bucket.Free;
        raise;
      end;
    end;

    bucket.Add(item);
  end;

  Result := scope.Release(groups);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.GroupJoin<T,U,K,R>(
  const aSource: TSource<T>;
  const aOther: TSource<U>;
  const aKeySelector: TConstFunc<T,K>;
  const aOtherKeySelector: TConstFunc<U,K>;
  const aResultSelector: TConstFunc<T,TSequence<U>,R>;
  const aComparer: IEqualityComparer<K>): TSequence<R>;
begin
  Ensure.IsTrue(Assigned(aKeySelector), 'KeySelector is nil')
        .IsTrue(Assigned(aOtherKeySelector), 'OtherKeySelector is nil')
        .IsTrue(Assigned(aResultSelector), 'ResultSelector is nil');

  var count := aSource.Count;

  if count = 0 then
  begin
    Result.Use(nil);
    exit;
  end;

  var scope: TScope;
  var comparer := TLx.Ensure<K>(aComparer);

  var lookup := scope.Owns(TObjectDictionary<K,TList<U>>.Create([doOwnsValues], comparer));

  // Build the lookup over the second source.

  for var i := 0 to Pred(aOther.Count) do
  begin
    var item := aOther[i];
    var key := aOtherKeySelector(item);
    var bucket: TList<U>;

    if not lookup.TryGetValue(key, bucket) then
    begin
      bucket := TList<U>.Create;

      try
        lookup.Add(key, bucket);
      except
        bucket.Free;
        raise;
      end;
    end;

    bucket.Add(item);
  end;

  // Materialise matching groups on demand.

  var groups := scope.Owns(TDictionary<K,TSequence<U>>.Create(comparer));

  var items: TArray<R>;
  SetLength(items, count);

  for var i := 0 to Pred(count) do
  begin
    var item := aSource[i];
    var key := aKeySelector(item);
    var group: TSequence<U>;

    if not groups.TryGetValue(key, group) then
    begin
      var bucket: TList<U>;

      if lookup.TryGetValue(key, bucket) then
      begin
        group.Use(bucket.ToArray);
        groups.Add(key, group);
      end
      else
        group.Use(nil);
    end;

    items[i] := aResultSelector(item, group);
  end;

  Result.Use(items);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.IndexOf<T>(const aSource: TSource<T>; const aItem: T; const aComparer: IEqualityComparer<T>): integer;
begin
  var comparer := TLx.Ensure<T>(aComparer);

  for var i := 0 to Pred(aSource.Count) do
    if comparer.Equals(aSource[i], aItem) then
      exit(i);

  Result := -1;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.IndexOf<T>(const aSource: array of T; const aItem: T; const aComparer: IEqualityComparer<T>): integer;
begin
  var comparer := TLx.Ensure<T>(aComparer);

  for var i := 0 to High(aSource) do
    if comparer.Equals(aSource[i], aItem) then
      exit(i);

  Result := -1;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.IndexOfSequence<T>(const aSource, aPattern: TSource<T>; const aComparer: IEqualityComparer<T>): integer;
begin
  if aPattern.IsEmpty then exit(0);

  if aPattern.Count > aSource.Count then exit(-1);

  var comparer := TLx.Ensure<T>(aComparer);
  var lastStart := aSource.Count - aPattern.Count;

  for var i := 0 to lastStart do
  begin
    var matched := true;

    for var j := aPattern.Low to aPattern.High do
      if not comparer.Equals(aSource[i + j], aPattern[j]) then
      begin
        matched := false;
        Break;
      end;

    if matched then exit(i);
  end;

  Result := -1;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Interleave<T>(const aFirst, aSecond: TSpan<T>): TSequence<T>;
begin
  var firstCount := aFirst.Count;
  var secondCount := aSecond.Count;
  var required := Int64(firstCount) + secondCount;

  Ensure.IsTrue(required <= MaxInt, 'Result count exceeds MaxInt');

  SetLength(Result.fItems, integer(required));

  var common := Min(firstCount, secondCount);

  for var i := 0 to Pred(common) do
  begin
    Result.fItems[i * 2] := aFirst[i];
    Result.fItems[i * 2 + 1] := aSecond[i];
  end;

  var index := common * 2;

  for var i := common to Pred(firstCount) do
  begin
    Result.fItems[index] := aFirst[i];
    Inc(index);
  end;

  for var i := common to Pred(secondCount) do
  begin
    Result.fItems[index] := aSecond[i];
    Inc(index);
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Interleave<T>(const aSource: TSpan<TSpan<T>>): TSequence<T>;
begin
  var required: Int64 := 0;
  var activeCount := 0;

  for var i := 0 to Pred(aSource.Count) do
  begin
    var count := aSource[i].Count;

    Inc(required, count);

    if count > 0 then
      Inc(activeCount);
  end;

  Ensure.IsTrue(required <= MaxInt, 'Result count exceeds MaxInt');

  SetLength(Result.fItems, integer(required));

  if required = 0 then exit;

  var active: TArray<integer>;
  SetLength(active, activeCount);

  var index := 0;

  for var i := 0 to Pred(aSource.Count) do
    if aSource[i].Count > 0 then
    begin
      active[index] := i;
      Inc(index);
    end;

  index := 0;

  var round := 0;

  while activeCount > 0 do
  begin
    var remaining := 0;

    for var i := 0 to Pred(activeCount) do
    begin
      var sourceIndex := active[i];
      var source := aSource[sourceIndex];

      Result.fItems[index] := source[round];
      Inc(index);

      if round < Pred(source.Count) then
      begin
        active[remaining] := sourceIndex;
        Inc(remaining);
      end;
    end;

    activeCount := remaining;
    Inc(round);
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Interleave<T>(const aSource: array of TSpan<T>): TSequence<T>;
begin
  var required: Int64 := 0;
  var activeCount := 0;

  for var i := 0 to High(aSource) do
  begin
    var count := aSource[i].Count;

    Inc(required, count);

    if count > 0 then
      Inc(activeCount);
  end;

  Ensure.IsTrue(required <= MaxInt, 'Result count exceeds MaxInt');

  SetLength(Result.fItems, integer(required));

  if required = 0 then exit;

  var active: TArray<integer>;
  SetLength(active, activeCount);

  var index := 0;

  for var i := 0 to High(aSource) do
    if aSource[i].Count > 0 then
    begin
      active[index] := i;
      Inc(index);
    end;

  index := 0;

  var round := 0;

  while activeCount > 0 do
  begin
    var remaining := 0;

    for var i := 0 to Pred(activeCount) do
    begin
      var sourceIndex := active[i];
      var source := aSource[sourceIndex];

      Result.fItems[index] := source[round];
      Inc(index);

      if round < Pred(source.Count) then
      begin
        active[remaining] := sourceIndex;
        Inc(remaining);
      end;
    end;

    activeCount := remaining;
    Inc(round);
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.InterleaveShort<T>(const aFirst, aSecond: TSpan<T>): TSequence<T>;
begin
  var common := Min(aFirst.Count, aSecond.Count);
  var required := Int64(common) * 2;

  Ensure.IsTrue(required <= MaxInt, 'Result count exceeds MaxInt');

  SetLength(Result.fItems, integer(required));

  for var i := 0 to Pred(common) do
  begin
    Result.fItems[i * 2] := aFirst[i];
    Result.fItems[i * 2 + 1] := aSecond[i];
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.InterleaveShort<T>(const aSource: TSpan<TSpan<T>>): TSequence<T>;
begin
  var sourceCount := aSource.Count;

  if sourceCount = 0 then
  begin
    Result.fItems := nil;
    exit;
  end;

  var common := MaxInt;

  for var i := 0 to Pred(sourceCount) do
  begin
    common := Min(common, aSource[i].Count);

    if common = 0 then
    begin
      Result.fItems := nil;
      exit;
    end;
  end;

  var required := Int64(common) * sourceCount;

  Ensure.IsTrue(required <= MaxInt, 'Result count exceeds MaxInt');

  SetLength(Result.fItems, integer(required));

  var index := 0;

  for var round := 0 to Pred(common) do
    for var i := 0 to Pred(sourceCount) do
    begin
      Result.fItems[index] := aSource[i][round];
      Inc(index);
    end;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.InterleaveShort<T>(const aSource: array of TSpan<T>): TSequence<T>;
begin
  var sourceCount := Length(aSource);

  if sourceCount = 0 then
  begin
    Result.fItems := nil;
    exit;
  end;

  var common := MaxInt;

  for var i := 0 to Pred(sourceCount) do
  begin
    common := Min(common, aSource[i].Count);

    if common = 0 then
    begin
      Result.fItems := nil;
      exit;
    end;
  end;

  var required := Int64(common) * sourceCount;

  Ensure.IsTrue(required <= MaxInt, 'Result count exceeds MaxInt');

  SetLength(Result.fItems, integer(required));

  var index := 0;

  for var round := 0 to Pred(common) do
    for var i := 0 to Pred(sourceCount) do
    begin
      Result.fItems[index] := aSource[i][round];
      Inc(index);
    end;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Intersect<T>(const aFirst, aSecond: TSource<T>; const aComparer: IEqualityComparer<T>): TSequence<T>;
begin
  var firstCount := aFirst.Count;
  var secondCount := aSecond.Count;

  SetLength(Result.fItems, Min(firstCount, secondCount));

  if Length(Result.fItems) = 0 then exit;

  var scope: TScope;
  var remaining := scope.Owns(TDictionary<T, Byte>.Create(TLx.Ensure<T>(aComparer)));

  for var i := 0 to Pred(secondCount) do
    remaining.TryAdd(aSecond[i], 0);

  var count := 0;

  for var i := 0 to Pred(firstCount) do
  begin
    var item := aFirst[i];

    if remaining.ContainsKey(item) then
    begin
      remaining.Remove(item);

      Result.fItems[count] := item;
      Inc(count);

      if remaining.Count = 0 then break;
    end;
  end;

  SetLength(Result.fItems, count);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Intersect<T>(
  const aFirst: TSource<T>;
  const aSecond: array of T;
  const aComparer: IEqualityComparer<T>): TSequence<T>;
begin
  var firstCount := aFirst.Count;
  var secondCount := Length(aSecond);

  SetLength(Result.fItems, Min(firstCount, secondCount));

  if Length(Result.fItems) = 0 then exit;

  var scope: TScope;
  var remaining := scope.Owns(TDictionary<T, Byte>.Create(TLx.Ensure<T>(aComparer)));

  for var i := 0 to Pred(secondCount) do
    remaining.TryAdd(aSecond[i], 0);

  var count := 0;

  for var i := 0 to Pred(firstCount) do
  begin
    var item := aFirst[i];

    if remaining.ContainsKey(item) then
    begin
      remaining.Remove(item);

      Result.fItems[count] := item;
      Inc(count);

      if remaining.Count = 0 then break;
    end;
  end;

  SetLength(Result.fItems, count);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Intersect<T>(
  const aFirst: array of T;
  const aSecond: TSource<T>;
  const aComparer: IEqualityComparer<T>): TSequence<T>;
begin
  var firstCount := Length(aFirst);
  var secondCount := aSecond.Count;

  SetLength(Result.fItems, Min(firstCount, secondCount));

  if Length(Result.fItems) = 0 then exit;

  var scope: TScope;
  var remaining := scope.Owns(TDictionary<T, Byte>.Create(TLx.Ensure<T>(aComparer)));

  for var i := 0 to Pred(secondCount) do
    remaining.TryAdd(aSecond[i], 0);

  var count := 0;

  for var i := 0 to Pred(firstCount) do
  begin
    if remaining.ContainsKey(aFirst[i]) then
    begin
      remaining.Remove(aFirst[i]);

      Result.fItems[count] := aFirst[i];
      Inc(count);

      if remaining.Count = 0 then break;
    end;
  end;

  SetLength(Result.fItems, count);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.IntersectBy<T, K>(
  const aFirst, aSecond: TSource<T>;
  const aKeySelector: TConstFunc<T, K>;
  const aComparer: IEqualityComparer<K>): TSequence<T>;
begin
  Ensure.IsTrue(Assigned(aKeySelector), 'KeySelector is nil');

  var firstCount := aFirst.Count;
  var secondCount := aSecond.Count;

  if (firstCount = 0) or (secondCount = 0) then
  begin
    Result.Use(nil);
    exit;
  end;

  var scope: TScope;

  var keys := scope.Owns(TDictionary<K, byte>.Create(TLx.Ensure<K>(aComparer)));

  for var i := 0 to Pred(secondCount) do
    keys.TryAdd(aKeySelector(aSecond[i]), 0);

  var capacity := firstCount;

  if keys.Count < capacity then
    capacity := keys.Count;

  var items: TArray<T>;
  SetLength(items, capacity);

  var count := 0;

  for var i := 0 to Pred(firstCount) do
  begin
    var item := aFirst[i];
    var key := aKeySelector(item);

    if keys.ContainsKey(key) then
    begin
      keys.Remove(key);

      items[count] := item;
      Inc(count);

      if keys.Count = 0 then
        break;
    end;
  end;

  SetLength(items, count);
  Result.Use(items);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Intersperse<T>(const aSource: TSource<T>; const aSeparator: T): TSequence<T>;
begin
  var count := aSource.Count;

  if count = 0 then
  begin
    Result.fItems := nil;
    exit;
  end;

  var required := Int64(count) * 2 - 1;
  Ensure.IsTrue(required <= MaxInt, 'Result count exceeds MaxInt');

  SetLength(Result.fItems, integer(required));

  for var i := 0 to count - 2 do
  begin
    Result.fItems[i * 2] := aSource[i];
    Result.fItems[i * 2 + 1] := aSeparator;
  end;

  Result.fItems[High(Result.fItems)] := aSource[Pred(count)];
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Intersperse<T>(const aSource: TSource<T>; const aFactory: TConstFunc<T, T>): TSequence<T>;
begin
  Ensure.IsTrue(Assigned(aFactory), 'Factory is nil');

  var count := aSource.Count;

  if count = 0 then
  begin
    Result.fItems := nil;
    exit;
  end;

  var required := Int64(count) * 2 - 1;
  Ensure.IsTrue(required <= MaxInt, 'Result count exceeds MaxInt');

  SetLength(Result.fItems, integer(required));

  for var i := 0 to count - 2 do
  begin
    var item := aSource[i];

    Result.fItems[i * 2] := item;
    Result.fItems[i * 2 + 1] := aFactory(item);
  end;

  Result.fItems[High(Result.fItems)] := aSource[Pred(count)];
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Intersperse<T>(const aSource: TSource<T>; const aFactory: TConstFunc<T, T, T>): TSequence<T>;
begin
  Ensure.IsTrue(Assigned(aFactory), 'Factory is nil');

  var count := aSource.Count;

  if count = 0 then
  begin
    Result.fItems := nil;
    exit;
  end;

  var required := Int64(count) * 2 - 1;
  Ensure.IsTrue(required <= MaxInt, 'Result count exceeds MaxInt');

  SetLength(Result.fItems, integer(required));

  var previous := aSource[0];

  for var i := 0 to count - 2 do
  begin
    var next := aSource[Succ(i)];

    Result.fItems[i * 2] := previous;
    Result.fItems[i * 2 + 1] := aFactory(previous, next);

    previous := next;
  end;

  Result.fItems[High(Result.fItems)] := previous;
end;


{----------------------------------------------------------------------------------------------------------------------}
class function TCx.IsPartitioned<T>(const aSource: TSource<T>; const aPredicate: TConstPredicate<T>): boolean;
begin
  Ensure.IsTrue(Assigned(aPredicate), 'Predicate is nil');

  var encounteredFalse := false;

  for var i := 0 to Pred(aSource.Count) do
  begin
    if aPredicate(aSource[i]) then
    begin
      if encounteredFalse then
        exit(false);
    end
    else
      encounteredFalse := true;
  end;

  Result := true;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.IsPermutation<T>(const aFirst, aSecond: TSource<T>; const aComparer: IEqualityComparer<T>): boolean;
begin
  var count := aFirst.Count;

  if count <> aSecond.Count then exit(false);
  if count = 0 then exit(true);

  var scope: TScope;
  var counts := scope.Owns(TDictionary<T, integer>.Create(TLx.Ensure<T>(aComparer)));

  for var i := 0 to Pred(count) do
  begin
    var item := aFirst[i];
    var frequency: integer;

    if counts.TryGetValue(item, frequency) then
      counts[item] := Succ(frequency)
    else
      counts.Add(item, 1);
  end;

  for var i := 0 to Pred(count) do
  begin
    var item := aSecond[i];
    var frequency: integer;

    if not counts.TryGetValue(item, frequency) then
      exit(false);

    if frequency = 0 then
      exit(false);

    counts[item] := Pred(frequency);
  end;

  Result := true;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Iterate<T>(const aCount: integer; const aSeed: T; const aFunc: TConstFunc<T, T>): TSequence<T>;
begin
  Ensure.IsTrue(aCount >= 0, 'Invalid count error')
        .IsTrue(Assigned(aFunc), 'Function not assigned error');

  SetLength(Result.fItems, aCount);

  if aCount = 0 then exit;

  Result.fItems[0] := aSeed;

  for var i := 1 to Pred(aCount) do
    Result.fItems[i] := aFunc(Result.fItems[Pred(i)]);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Join<T,U,K,R>(
  const aSource: TSource<T>;
  const aOther: TSource<U>;
  const aKeySelector: TConstFunc<T,K>;
  const aOtherKeySelector: TConstFunc<U,K>;
  const aResultSelector: TConstFunc<T,U,R>;
  const aComparer: IEqualityComparer<K>): TSequence<R>;
begin
  Ensure.IsTrue(Assigned(aKeySelector), 'KeySelector is nil')
        .IsTrue(Assigned(aOtherKeySelector), 'OtherKeySelector is nil')
        .IsTrue(Assigned(aResultSelector), 'ResultSelector is nil');

  var count := aSource.Count;
  var otherCount := aOther.Count;

  if (count = 0) or (otherCount = 0) then
  begin
    Result.Use(nil);
    exit;
  end;

  var scope: TScope;

  var lookup := scope.Owns(TObjectDictionary<K,TList<U>>.Create([doOwnsValues], TLx.Ensure<K>(aComparer)));

  // Build the lookup over the second source.

  for var i := 0 to Pred(otherCount) do
  begin
    var item := aOther[i];
    var key := aOtherKeySelector(item);
    var bucket: TList<U>;

    if not lookup.TryGetValue(key, bucket) then
    begin
      bucket := TList<U>.Create;

      try
        lookup.Add(key, bucket);
      except
        bucket.Free;
        raise;
      end;
    end;

    bucket.Add(item);
  end;

  // Project every matching pair.

  var items := scope.Owns(TList<R>.Create);

  for var i := 0 to Pred(count) do
  begin
    var item := aSource[i];
    var key := aKeySelector(item);
    var bucket: TList<U>;

    if lookup.TryGetValue(key, bucket) then
      for var j := 0 to Pred(bucket.Count) do
        items.Add(aResultSelector(item, bucket[j]));
  end;

  Result.Use(items.ToArray);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.IsSorted<T>(const aSource: TSource<T>; const aComparer: IComparer<T>): boolean;
begin
  var count := aSource.Count;

  if count <= 1 then exit(true);

  var comparer := TLx.Ensure<T>(aComparer);
  var previous := aSource[0];

  for var i := 1 to Pred(count) do
  begin
    var item := aSource[i];

    if comparer.Compare(previous, item) > 0 then exit(false);

    previous := item;
  end;

  Result := true;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.IsSortedBy<T, K>(
  const aSource: TSource<T>;
  const aKeySelector: TConstFunc<T, K>;
  const aComparer: IComparer<K>): boolean;
begin
  Ensure.IsTrue(Assigned(aKeySelector), 'KeySelector is nil');

  var count := aSource.Count;

  if count <= 1 then exit(true);

  var comparer := TLx.Ensure<K>(aComparer);
  var previous := aKeySelector(aSource[0]);

  for var i := 1 to Pred(count) do
  begin
    var key := aKeySelector(aSource[i]);

    if comparer.Compare(previous, key) > 0 then exit(false);

    previous := key;
  end;

  Result := true;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.IsSubsetOf<T>(const aFirst, aSecond: TSource<T>; const aComparer: IEqualityComparer<T>): boolean;
begin
  if aFirst.IsEmpty then exit(true);
  if aSecond.IsEmpty then exit(false);

  var scope: TScope;
  var membership := scope.Owns(TDictionary<T, byte>.Create(TLx.Ensure<T>(aComparer)));

  for var i := 0 to Pred(aSecond.Count) do
    membership.TryAdd(aSecond[i], 0);

  for var i := 0 to Pred(aFirst.Count) do
    if not membership.ContainsKey(aFirst[i]) then
      exit(False);

  Result := True;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.IsSubsetOf<T>(const aFirst, aSecond: array of T; const aComparer: IEqualityComparer<T>): boolean;
begin
  var First: TSpan<T> := aFirst;
  var second: TSpan<T> := aSecond;

  Result := IsSubsetOf<T>(First, second, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.IsSupersetOf<T>(const aFirst, aSecond: TSource<T>; const aComparer: IEqualityComparer<T>): boolean;
begin
  Result := IsSubsetOf<T>(aSecond, aFirst, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.IsSupersetOf<T>(const aFirst, aSecond: array of T; const aComparer: IEqualityComparer<T>): boolean;
begin
  Result := IsSubsetOf<T>(aSecond, aFirst, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Last<T>(const aSource: TSource<T>): TOption<T>;
begin
  if aSource.IsEmpty then
    Result.SetNone
  else
    Result.SetSome(aSource[Pred(aSource.Count)]);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Last<T>(const aSource: TSource<T>; const aPredicate: TConstPredicate<T>): TOption<T>;
begin
  Ensure.IsTrue(Assigned(aPredicate), 'Predicate is nil');

  for var i := Pred(aSource.Count) downto 0 do
  begin
    var item := aSource[i];

    if aPredicate(item) then
    begin
      Result.SetSome(item);
      exit;
    end;
  end;

  Result.SetNone;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Last<T>(const aSource: array of T; const aPredicate: TConstPredicate<T>): TOption<T>;
begin
  Ensure.IsTrue(Assigned(aPredicate), 'Predicate is nil');

  for var i := High(aSource) downto 0 do
  begin
    var item := aSource[i];

    if aPredicate(item) then
    begin
      Result.SetSome(item);
      exit;
    end;
  end;

  Result.SetNone;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.LastIndexOf<T>(
  const aSource: TSource<T>;
  const aItem: T;
  const aComparer: IEqualityComparer<T>): integer;
begin
  var comparer := TLx.Ensure<T>(aComparer);

  for var i := Pred(aSource.Count) downto 0 do
    if comparer.Equals(aSource[i], aItem) then
      exit(i);

  Result := -1;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.LastIndexOf<T>(
  const aSource: array of T;
  const aItem: T;
  const aComparer: IEqualityComparer<T>): integer;
begin
  var comparer := TLx.Ensure<T>(aComparer);

  for var i := High(aSource) downto 0 do
    if comparer.Equals(aSource[i], aItem) then
      exit(i);

  Result := -1;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.LastIndexOfSequence<T>(
  const aSource, aPattern: TSource<T>;
  const aComparer: IEqualityComparer<T>): integer;
begin
  if aPattern.IsEmpty then exit(aSource.Count);

  if aPattern.Count > aSource.Count then exit(-1);

  var comparer := TLx.Ensure<T>(aComparer);
  var lastStart := aSource.Count - aPattern.Count;

  for var i := lastStart downto 0 do
  begin
    var matched := True;

    for var j := aPattern.Low to aPattern.High do
      if not comparer.Equals(aSource[i + j], aPattern[j]) then
      begin
        matched := False;
        break;
      end;

    if matched then exit(i);
  end;

  Result := -1;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.LeftJoin<T,U,K,R>(
  const aSource: TSource<T>;
  const aOther: TSource<U>;
  const aKeySelector: TConstFunc<T,K>;
  const aOtherKeySelector: TConstFunc<U,K>;
  const aResultSelector: TConstFunc<T,TOption<U>,R>;
  const aComparer: IEqualityComparer<K>): TSequence<R>;
begin
  Ensure.IsTrue(Assigned(aKeySelector), 'KeySelector is nil')
        .IsTrue(Assigned(aOtherKeySelector), 'OtherKeySelector is nil')
        .IsTrue(Assigned(aResultSelector), 'ResultSelector is nil');

  var count := aSource.Count;

  if count = 0 then
  begin
    Result.Use(nil);
    exit;
  end;

  var scope: TScope;
  var comparer := TLx.Ensure<K>(aComparer);

  var lookup := scope.Owns(TObjectDictionary<K,TList<U>>.Create([doOwnsValues], comparer));

  for var i := 0 to Pred(aOther.Count) do
  begin
    var item := aOther[i];
    var key := aOtherKeySelector(item);
    var bucket: TList<U>;

    if not lookup.TryGetValue(key, bucket) then
    begin
      bucket := TList<U>.Create;

      try
        lookup.Add(key, bucket);
      except
        bucket.Free;
        raise;
      end;
    end;

    bucket.Add(item);
  end;

  var items := scope.Owns(TList<R>.Create);
  var other: TOption<U>;

  for var i := 0 to Pred(count) do
  begin
    var item := aSource[i];
    var key := aKeySelector(item);
    var bucket: TList<U>;

    if lookup.TryGetValue(key, bucket) then
    begin
      for var j := 0 to Pred(bucket.Count) do
      begin
        other.SetSome(bucket[j]);
        items.Add(aResultSelector(item, other));
      end;
    end
    else
    begin
      other.SetNone;
      items.Add(aResultSelector(item, other));
    end;
  end;

  Result.Use(items.ToArray);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.LexicographicalCompare<T>(
  const aFirst, aSecond: TSource<T>;
  const aComparer: IComparer<T>): integer;
begin
  var firstCount := aFirst.Count;
  var secondCount := aSecond.Count;
  var count := firstCount;

  if secondCount < count then
    count := secondCount;

  if count > 0 then
  begin
    var comparer := TLx.Ensure<T>(aComparer);

    for var i := 0 to Pred(count) do
    begin
      Result := comparer.Compare(aFirst[i], aSecond[i]);

      if Result <> 0 then
        exit;
    end;
  end;

  Result := firstCount - secondCount;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.LinSpace(const aLow, aHigh: double; const aCount: integer): TNumSequence;
begin
  Ensure.IsTrue(not IsNan(aLow) and not IsInfinite(aLow), 'Invalid lower bound error')
        .IsTrue(not IsNan(aHigh) and not IsInfinite(aHigh), 'Invalid upper bound error')
        .IsTrue(aLow <= aHigh, 'Invalid range error')
        .IsTrue(aCount >= 0, 'Invalid count error');

  SetLength(Result.fItems, aCount);

  for var i := 0 to Pred(aCount) do
    Result.fItems[i] := Interpolate(aLow, aHigh, i, aCount);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.LinSpace<T>(const aLow, aHigh: double; const aCount: integer; const aFunc: TConstFunc<double, T>): TSequence<T>;
begin
  Ensure.IsTrue(not IsNan(aLow) and not IsInfinite(aLow), 'Invalid lower bound error')
        .IsTrue(not IsNan(aHigh) and not IsInfinite(aHigh), 'Invalid upper bound error')
        .IsTrue(aLow <= aHigh, 'Invalid range error')
        .IsTrue(aCount >= 0, 'Invalid count error')
        .IsTrue(Assigned(aFunc), 'Function not assigned error');

  SetLength(Result.fItems, aCount);

  for var i := 0 to Pred(aCount) do
    Result.fItems[i] := aFunc(Interpolate(aLow, aHigh, i, aCount));
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.LowerBound<T>(const aSource: TSource<T>; const aItem: T; const aComparer: IComparer<T>): integer;
begin
  var lower := 0;
  var upper := aSource.Count;

  if upper = 0 then exit(0);

  var comparer := TLx.Ensure<T>(aComparer);

  while lower < upper do
  begin
    var middle := lower + (upper - lower) div 2;

    if comparer.Compare(aSource[middle], aItem) < 0 then
      lower := Succ(middle)
    else
      upper := middle;
  end;

  Result := lower;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.LowerBoundBy<T, K>(
  const aSource: TSource<T>;
  const aKey: K;
  const aKeySelector: TConstFunc<T, K>;
  const aComparer: IComparer<K>): integer;
begin
  Ensure.IsTrue(Assigned(aKeySelector), 'KeySelector is nil');

  var lower := 0;
  var upper := aSource.Count;

  if upper = 0 then exit(0);

  var comparer := TLx.Ensure<K>(aComparer);

  while lower < upper do
  begin
    var middle := lower + (upper - lower) div 2;

    if comparer.Compare(aKeySelector(aSource[middle]), aKey) < 0 then
      lower := Succ(middle)
    else
      upper := middle;
  end;

  Result := lower;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Map<T, R>(const aSource: TSource<T>; const aFunc: TConstFunc<T, R>): TSequence<R>;
begin
  Ensure.IsTrue(Assigned(aFunc), 'Function not assigned error');

  SetLength(Result.fItems, aSource.Count);

  for var i := 0 to Pred(aSource.Count) do
    Result.fItems[i] := aFunc(aSource[i]);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Map<T, R>(const aSource: array of T; const aFunc: TConstFunc<T, R>): TSequence<R>;
begin
  Ensure.IsTrue(Assigned(aFunc), 'Function not assigned error');

  SetLength(Result.fItems, Length(aSource));

  for var i := 0 to High(aSource) do
    Result.fItems[i] := aFunc(aSource[i]);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.IndexMap<T, R>(const aSource: TSource<T>; const aFunc: TConstFunc<TIndex<T>, integer, R>): TSequence<R>;
begin
  Ensure.IsTrue(Assigned(aFunc), 'Function not assigned error');

  var index := aSource.ToIndex;

  var items: TArray<R>;
  SetLength(items, index.Count);

  for var i := index.Low to index.High do
    items[i] := aFunc(index, i);

  Result.fItems := items;
end;

{----------------------------------------------------------------------------------------------------------------------}
class procedure TCx.MapIn<T>(const aSource: TSlice<T>; const aFunc: TConstFunc<T,T>);
begin
  Ensure.IsTrue(Assigned(aFunc), 'Projection is nil');

  for var i := aSource.Low to aSource.High do
    aSource[i] := aFunc(aSource[i]);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.MinBy<T, K>(
  const aSource: TSource<T>;
  const aKeySelector: TConstFunc<T, K>;
  const aComparer: IComparer<K>): TOption<T>;
begin
  Ensure.IsTrue(Assigned(aKeySelector), 'KeySelector is nil');

  if aSource.Count = 0 then
  begin
    Result.SetNone;
    exit;
  end;

  var comparer := TLx.Ensure<K>(aComparer);

  var candidate := aSource[0];
  var candidateKey := aKeySelector(candidate);

  for var i := 1 to Pred(aSource.Count) do
  begin
    var item := aSource[i];
    var key := aKeySelector(item);

    if comparer.Compare(key, candidateKey) < 0 then
    begin
      candidate := item;
      candidateKey := key;
    end;
  end;

  Result.SetSome(candidate);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.MinMaxBy<T, K>(
  const aSource: TSource<T>;
  const aKeySelector: TConstFunc<T, K>;
  const aComparer: IComparer<K>): TOption<TMinMax<T>>;
begin
  Ensure.IsTrue(Assigned(aKeySelector), 'KeySelector is nil');

  var count := aSource.Count;

  if count = 0 then
  begin
    Result.SetNone;
    exit;
  end;

  var extrema: TMinMax<T>;

  var first := aSource[0];
  var firstKey := aKeySelector(first);

  extrema.Min := first;
  extrema.Max := first;

  if count = 1 then
  begin
    Result.SetSome(extrema);
    exit;
  end;

  var minKey := firstKey;
  var maxKey := firstKey;

  var comparer := TLx.Ensure<K>(aComparer);
  var index := 1;

  // Initialise from the first pair for even cardinalities.

  if not Odd(count) then
  begin
    var second := aSource[1];
    var secondKey := aKeySelector(second);

    var comparison := comparer.Compare(firstKey, secondKey);

    if comparison < 0 then
    begin
      extrema.Max := second;
      maxKey := secondKey;
    end
    else if comparison > 0 then
    begin
      extrema.Min := second;
      minKey := secondKey;
    end;

    index := 2;
  end;

  // Process the remaining elements in pairs.

  while index < count do
  begin
    var left := aSource[index];
    var leftKey := aKeySelector(left);

    var right := aSource[Succ(index)];
    var rightKey := aKeySelector(right);

    var comparison := comparer.Compare(leftKey, rightKey);

    var minCandidate: T;
    var maxCandidate: T;

    var minCandidateKey: K;
    var maxCandidateKey: K;

    if comparison < 0 then
    begin
      minCandidate := left;
      minCandidateKey := leftKey;

      maxCandidate := right;
      maxCandidateKey := rightKey;
    end
    else if comparison > 0 then
    begin
      minCandidate := right;
      minCandidateKey := rightKey;

      maxCandidate := left;
      maxCandidateKey := leftKey;
    end
    else
    begin
      minCandidate := left;
      minCandidateKey := leftKey;

      maxCandidate := left;
      maxCandidateKey := leftKey;
    end;

    if comparer.Compare(minCandidateKey, minKey) < 0 then
    begin
      extrema.Min := minCandidate;
      minKey := minCandidateKey;
    end;

    if comparer.Compare(maxCandidateKey, maxKey) > 0 then
    begin
      extrema.Max := maxCandidate;
      maxKey := maxCandidateKey;
    end;

    Inc(index, 2);
  end;

  Result.SetSome(extrema);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.MinMaxValue<T>(const aSource: TSource<T>; const aComparer: IComparer<T>): TOption<TMinMax<T>>;
begin
  var count := aSource.Count;

  if count = 0 then
  begin
    Result.SetNone;
    exit;
  end;

  var extrema: TMinMax<T>;
  var first := aSource[0];

  extrema.Min := first;
  extrema.Max := first;

  if count = 1 then
  begin
    Result.SetSome(extrema);
    exit;
  end;

  var comparer := TLx.Ensure<T>(aComparer);
  var index := 1;

  // Initialise from the first pair for even cardinalities.

  if not Odd(count) then
  begin
    var second := aSource[1];
    var comparison := comparer.Compare(first, second);

    if comparison < 0 then
      extrema.Max := second
    else if comparison > 0 then
      extrema.Min := second;

    index := 2;
  end;

  // Process the remaining elements in pairs.

  while index < count do
  begin
    var left := aSource[index];
    var right := aSource[Succ(index)];

    var comparison := comparer.Compare(left, right);

    var minCandidate: T;
    var maxCandidate: T;

    if comparison < 0 then
    begin
      minCandidate := left;
      maxCandidate := right;
    end
    else if comparison > 0 then
    begin
      minCandidate := right;
      maxCandidate := left;
    end
    else
    begin
      minCandidate := left;
      maxCandidate := left;
    end;

    if comparer.Compare(minCandidate, extrema.Min) < 0 then
      extrema.Min := minCandidate;

    if comparer.Compare(maxCandidate, extrema.Max) > 0 then
      extrema.Max := maxCandidate;

    Inc(index, 2);
  end;

  Result.SetSome(extrema);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.MaxBy<T, K>(
  const aSource: TSource<T>;
  const aKeySelector: TConstFunc<T, K>;
  const aComparer: IComparer<K>): TOption<T>;
begin
  Ensure.IsTrue(Assigned(aKeySelector), 'KeySelector is nil');

  if aSource.Count = 0 then
  begin
    Result.SetNone;
    exit;
  end;

  var comparer := TLx.Ensure<K>(aComparer);

  var candidate := aSource[0];
  var candidateKey := aKeySelector(candidate);

  for var i := 1 to Pred(aSource.Count) do
  begin
    var item := aSource[i];
    var key := aKeySelector(item);

    if comparer.Compare(key, candidateKey) > 0 then
    begin
      candidate := item;
      candidateKey := key;
    end;
  end;

  Result.SetSome(candidate);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.MinValue<T>(const aSource: TSource<T>; const aComparer: IComparer<T>): TOption<T>;
begin
  if aSource.IsEmpty then
  begin
    Result.SetNone;
    exit;
  end;

  var comparer := TLx.Ensure<T>(aComparer);
  var candidate := aSource[0];

  for var i := 1 to Pred(aSource.Count) do
  begin
    var item := aSource[i];

    if comparer.Compare(item, candidate) < 0 then
      candidate := item;
  end;

  Result.SetSome(candidate);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.MinValue<T>(const aSource: array of T; const aComparer: IComparer<T>): TOption<T>;
begin
  if Length(aSource) = 0 then
  begin
    Result.SetNone;
    exit;
  end;

  var comparer := TLx.Ensure<T>(aComparer);
  var candidate := aSource[0];

  for var i := 1 to High(aSource) do
    if comparer.Compare(aSource[i], candidate) < 0 then
      candidate := aSource[i];

  Result.SetSome(candidate);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.MaxValue<T>(const aSource: TSource<T>; const aComparer: IComparer<T>): TOption<T>;
begin
  if aSource.IsEmpty then
  begin
    Result.SetNone;
    exit;
  end;

  var comparer := TLx.Ensure<T>(aComparer);
  var candidate := aSource[0];

  for var i := 1 to Pred(aSource.Count) do
  begin
    var item := aSource[i];

    if comparer.Compare(item, candidate) > 0 then
      candidate := item;
  end;

  Result.SetSome(candidate);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.MaxValue<T>(const aSource: array of T; const aComparer: IComparer<T>): TOption<T>;
begin
  if Length(aSource) = 0 then
  begin
    Result.SetNone;
    exit;
  end;

  var comparer := TLx.Ensure<T>(aComparer);
  var candidate := aSource[0];

  for var i := 1 to High(aSource) do
    if comparer.Compare(aSource[i], candidate) > 0 then
      candidate := aSource[i];

  Result.SetSome(candidate);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Merge<T>(const aFirst, aSecond: TSource<T>; const aComparer: IComparer<T>): TSequence<T>;
begin
  var firstCount := aFirst.Count;
  var secondCount := aSecond.Count;

  Ensure.IsTrue(Int64(firstCount) + secondCount <= MaxInt, 'Combined count exceeds maximum supported count');

  SetLength(Result.fItems, firstCount + secondCount);

  var firstIndex := 0;
  var secondIndex := 0;
  var resultIndex := 0;

  if (firstCount > 0) and (secondCount > 0) then
  begin
    var comparer := TLx.Ensure<T>(aComparer);

    while (firstIndex < firstCount) and (secondIndex < secondCount) do
    begin
      if comparer.Compare(aFirst[firstIndex], aSecond[secondIndex]) <= 0 then
      begin
        Result.fItems[resultIndex] := aFirst[firstIndex];
        Inc(firstIndex);
      end
      else
      begin
        Result.fItems[resultIndex] := aSecond[secondIndex];
        Inc(secondIndex);
      end;

      Inc(resultIndex);
    end;
  end;

  while firstIndex < firstCount do
  begin
    Result.fItems[resultIndex] := aFirst[firstIndex];
    Inc(firstIndex);
    Inc(resultIndex);
  end;

  while secondIndex < secondCount do
  begin
    Result.fItems[resultIndex] := aSecond[secondIndex];
    Inc(secondIndex);
    Inc(resultIndex);
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
class procedure TCx.MoveIn<T>(const aSource: TSlice<T>; const aFromIndex, aToIndex: integer);
begin
  Ensure.IsTrue((aFromIndex >= aSource.Low) and (aFromIndex <= aSource.High), 'Source index out of range');
  Ensure.IsTrue((aToIndex >= aSource.Low) and (aToIndex <= aSource.High), 'Destination index out of range');

  if aFromIndex = aToIndex then exit;

  var item := aSource[aFromIndex];

  if aFromIndex < aToIndex then
    for var i := aFromIndex to Pred(aToIndex) do
      aSource[i] := aSource[i + 1]
  else
    for var i := aFromIndex downto Succ(aToIndex) do
      aSource[i] := aSource[i - 1];

  aSource[aToIndex] := item;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.None<T>(const aSource: TSource<T>; const aPredicate: TConstPredicate<T>): boolean;
begin
  Result := not Any<T>(aSource, aPredicate);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.None<T>(const aSource: array of T; const aPredicate: TConstPredicate<T>): boolean;
begin
  Result := not Any<T>(aSource, aPredicate);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.NextPermutation<T>(const aSource: TSlice<T>; const aComparer: IComparer<T>): boolean;
begin
  var count := aSource.Count;

  if count < 2 then
    exit(false);

  var comparer := TLx.Ensure<T>(aComparer);

  // Find the rightmost ascending pair.

  var pivot := count - 2;

  while pivot >= 0 do
  begin
    if comparer.Compare(aSource[pivot], aSource[pivot + 1]) < 0 then
      break;

    Dec(pivot);
  end;

  // Already the greatest permutation.

  if pivot < 0 then
    exit(false);

  // Find the rightmost element greater than the pivot.

  var successor := Pred(count);
  var pivotItem := aSource[pivot];

  while comparer.Compare(aSource[successor], pivotItem) <= 0 do
    Dec(successor);

  // Exchange the pivot and its successor.

  aSource[pivot] := aSource[successor];
  aSource[successor] := pivotItem;

  // Reverse the suffix.

  var left := Succ(pivot);
  var right := Pred(count);

  while left < right do
  begin
    var item := aSource[left];

    aSource[left] := aSource[right];
    aSource[right] := item;

    Inc(left);
    Dec(right);
  end;

  Result := true;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.NthElement<T>(
  const aSource: TSource<T>;
  const aIndex: integer;
  const aComparer: IComparer<T>): TOption<T>;
begin
  var count := aSource.Count;

  if (aIndex < 0) or (aIndex >= count) then
  begin
    Result.SetNone;
    exit;
  end;

  if count = 1 then
  begin
    Result.SetSome(aSource[0]);
    exit;
  end;

  var comparer := TLx.Ensure<T>(aComparer);
  var items := aSource.ToArray;

  var lower := 0;
  var upper := Pred(count);

  while lower < upper do
  begin
    var pivot := items[lower + (upper - lower) div 2];

    var left := lower;
    var right := upper;
    var index := lower;

    while index <= right do
    begin
      var comparison := comparer.Compare(items[index], pivot);

      if comparison < 0 then
      begin
        var item := items[left];
        items[left] := items[index];
        items[index] := item;

        Inc(left);
        Inc(index);
      end
      else if comparison > 0 then
      begin
        var item := items[right];
        items[right] := items[index];
        items[index] := item;

        Dec(right);
      end
      else
        Inc(index);
    end;

    if aIndex < left then
      upper := Pred(left)
    else if aIndex > right then
      lower := Succ(right)
    else
      break;
  end;

  Result.SetSome(items[aIndex]);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.NthElementBy<T, K>(
  const aSource: TSource<T>;
  const aIndex: integer;
  const aKeySelector: TConstFunc<T, K>;
  const aComparer: IComparer<K>): TOption<T>;
begin
  Ensure.IsTrue(Assigned(aKeySelector), 'KeySelector is nil');

  var count := aSource.Count;

  if (aIndex < 0) or (aIndex >= count) then
  begin
    Result.SetNone;
    exit;
  end;

  if count = 1 then
  begin
    var item := aSource[0];
    aKeySelector(item);
    Result.SetSome(item);
    exit;
  end;

  var comparer := TLx.Ensure<K>(aComparer);

  var items: TArray<T>;
  var keys: TArray<K>;

  SetLength(items, count);
  SetLength(keys, count);

  for var i := 0 to Pred(count) do
  begin
    items[i] := aSource[i];
    keys[i] := aKeySelector(items[i]);
  end;

  var lower := 0;
  var upper := Pred(count);

  while lower < upper do
  begin
    var pivot := keys[lower + (upper - lower) div 2];

    var left := lower;
    var right := upper;
    var index := lower;

    while index <= right do
    begin
      var comparison := comparer.Compare(keys[index], pivot);

      if comparison < 0 then
      begin
        var item := items[left];
        items[left] := items[index];
        items[index] := item;

        var key := keys[left];
        keys[left] := keys[index];
        keys[index] := key;

        Inc(left);
        Inc(index);
      end
      else if comparison > 0 then
      begin
        var item := items[right];
        items[right] := items[index];
        items[index] := item;

        var key := keys[right];
        keys[right] := keys[index];
        keys[index] := key;

        Dec(right);
      end
      else
        Inc(index);
    end;

    if aIndex < left then
      upper := Pred(left)
    else if aIndex > right then
      lower := Succ(right)
    else
      break;
  end;

  Result.SetSome(items[aIndex]);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.OfType<T, R>(const aSource: TSource<T>): TSequence<R>;
begin
  SetLength(Result.fItems, aSource.Count);

  var count := 0;

  for var i := 0 to Pred(aSource.Count) do
  begin
    var item := aSource[i];

    if item is R then
    begin
      Result.fItems[count] := item as R;
      Inc(count);
    end;
  end;

  SetLength(Result.fItems, count);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Overlaps<T>(const aFirst, aSecond: TSource<T>; const aComparer: IEqualityComparer<T>): boolean;
begin
  if aFirst.IsEmpty or aSecond.IsEmpty then exit(false);

  var smaller := aFirst;
  var larger := aSecond;

  if smaller.Count > larger.Count then
    TLx.Swap<TSource<T>>(smaller, larger);

  var scope: TScope;
  var membership := scope.Owns(TDictionary<T, byte>.Create(TLx.Ensure<T>(aComparer)));

  for var i := 0 to Pred(smaller.Count) do
    membership.TryAdd(smaller[i], 0);

  for var i := 0 to Pred(larger.Count) do
    if membership.ContainsKey(larger[i]) then
      exit(true);

  Result := false;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Overlaps<T>(const aFirst, aSecond: array of T; const aComparer: IEqualityComparer<T>): boolean;
begin
  var First: TSpan<T> := aFirst;
  var second: TSpan<T> := aSecond;

  Result := Overlaps<T>(First, second, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Pairwise<T, R>(const aSource: TSource<T>; const aFunc: TConstFunc<T, T, R>): TSequence<R>;
begin
  Ensure.IsTrue(Assigned(aFunc), 'Projection is nil');

  var count := Max(0, Pred(aSource.Count));

  SetLength(Result.fItems, count);

  for var i := 0 to Pred(count) do
    Result.fItems[i] := aFunc(aSource[i], aSource[Succ(i)]);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Pairwise<T, R>(const aSource: array of T; const aFunc: TConstFunc<T, T, R>): TSequence<R>;
begin
  Ensure.IsTrue(Assigned(aFunc), 'Projection is nil');

  var count := Max(0, High(aSource));

  SetLength(Result.fItems, count);

  for var i := 0 to Pred(count) do
    Result.fItems[i] := aFunc(aSource[i], aSource[Succ(i)]);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Partition<T>(const aSource: TSource<T>; const aPredicate: TConstPredicate<T>): TPartition<T>;
begin
  Ensure.IsTrue(Assigned(aPredicate), 'Predicate is nil');

  var count := aSource.Count;

  SetLength(Result.Accepted.fItems, count);
  SetLength(Result.Rejected.fItems, count);

  var accepted := 0;
  var rejected := 0;

  for var i := 0 to Pred(count) do
  begin
    var item := aSource[i];

    if aPredicate(item) then
    begin
      Result.Accepted.fItems[accepted] := item;
      Inc(accepted);
    end
    else
    begin
      Result.Rejected.fItems[rejected] := item;
      Inc(rejected);
    end;
  end;

  SetLength(Result.Accepted.fItems, accepted);
  SetLength(Result.Rejected.fItems, rejected);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.PartitionIn<T>(const aSource: TSlice<T>; const aPredicate: TConstPredicate<T>): integer;
begin
  Ensure.IsTrue(Assigned(aPredicate), 'Predicate is nil');

  Result := 0;

  if aSource.IsEmpty then exit;

  var rejected: TArray<T>;
  SetLength(rejected, aSource.Count);

  var rejectedCount := 0;

  for var i := aSource.Low to aSource.High do
  begin
    var item := aSource[i];

    if aPredicate(item) then
    begin
      if Result <> i then
        aSource[Result] := item;

      Inc(Result);
    end
    else
    begin
      rejected[rejectedCount] := item;
      Inc(rejectedCount);
    end;
  end;

  if (Result = 0) or (rejectedCount = 0) then exit;

  SetLength(rejected, rejectedCount);

  var rejectedSpan: TSpan<T> := rejected;

  CopyFromIn<T>(Slice<T>(aSource, Result), rejectedSpan);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.PartitionPoint<T>(const aSource: TSource<T>; const aPredicate: TConstPredicate<T>): integer;
begin
  Ensure.IsTrue(Assigned(aPredicate), 'Predicate is nil');

  var lower := 0;
  var upper := aSource.Count;

  while lower < upper do
  begin
    var middle := lower + (upper - lower) div 2;

    if aPredicate(aSource[middle]) then
      lower := Succ(middle)
    else
      upper := middle;
  end;

  Result := lower;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.PrevPermutation<T>(const aSource: TSlice<T>; const aComparer: IComparer<T>): boolean;
begin
  var count := aSource.Count;

  if count < 2 then
    exit(false);

  var comparer := TLx.Ensure<T>(aComparer);

  // Find the rightmost descending pair.

  var pivot := count - 2;

  while pivot >= 0 do
  begin
    if comparer.Compare(aSource[pivot], aSource[pivot + 1]) > 0 then
      break;

    Dec(pivot);
  end;

  // Already the smallest permutation.

  if pivot < 0 then
    exit(false);

  // Find the rightmost element smaller than the pivot.

  var predecessor := Pred(count);
  var pivotItem := aSource[pivot];

  while comparer.Compare(aSource[predecessor], pivotItem) >= 0 do
    Dec(predecessor);

  // Exchange the pivot and its predecessor.

  aSource[pivot] := aSource[predecessor];
  aSource[predecessor] := pivotItem;

  // Reverse the suffix.

  var left := Succ(pivot);
  var right := Pred(count);

  while left < right do
  begin
    var item := aSource[left];

    aSource[left] := aSource[right];
    aSource[right] := item;

    Inc(left);
    Dec(right);
  end;

  Result := true;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Range(const aLow, aHigh: integer): TIntSequence;
begin
  var count := Int64(aHigh) - aLow + 1;

  Ensure.IsTrue(aLow  <= aHigh, 'Invalid range error')
        .IsTrue(count <= MaxInt, 'Range exceeds maximum length error');

  SetLength(Result.fItems, count);

  for var i := 0 to Pred(count) do
    Result.fItems[i] := aLow + i;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Range(const aLow, aHigh, aStep: integer): TIntSequence;
begin
  Ensure.IsTrue(aLow <= aHigh, 'Invalid range error')
        .IsTrue(aStep > 0, 'Invalid step error');

  var count := (Int64(aHigh) - aLow) div aStep + 1;

  Ensure.IsTrue(count <= MaxInt, 'Range exceeds maximum length error');

  SetLength(Result.fItems, count);

  for var i := 0 to Pred(count) do
    Result.fItems[i] := integer(Int64(aLow) + Int64(i) * aStep);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Range<T>(const aLow, aHigh: integer; const aFunc: TConstFunc<integer, T>): TSequence<T>;
begin
  var count := Int64(aHigh) - aLow + 1;

  Ensure.IsTrue(aLow  <= aHigh, 'Invalid range error')
        .IsTrue(count <= MaxInt, 'Range exceeds maximum length error')
        .IsTrue(Assigned(aFunc), 'Missing factory function error');

  SetLength(Result.fItems, count);

  for var i := 0 to Pred(count) do
    Result.fItems[i] := aFunc(aLow + i);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Range<T>(const aLow, aHigh, aStep: integer; const aFunc: TConstFunc<integer, T>): TSequence<T>;
begin
  Ensure.IsTrue(aLow <= aHigh, 'Invalid range error')
        .IsTrue(aStep > 0, 'Invalid step error')
        .IsTrue(Assigned(aFunc), 'Function not assigned error');

  var count := (Int64(aHigh) - aLow) div aStep + 1;

  Ensure.IsTrue(count <= MaxInt, 'Range exceeds maximum length error');

  SetLength(Result.fItems, count);

  for var i := 0 to Pred(count) do
    Result.fItems[i] := aFunc(integer(Int64(aLow) + Int64(i) * aStep));
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Random(const aLow, aHigh, aCount: integer): TIntSequence;
begin
  Ensure.IsTrue(aLow <= aHigh, 'Invalid random range error')
        .isTrue(aCount >= 0, 'Count exceeds the maximum length error');

  SetLength(Result.fItems, aCount);

  var range := Int64(aHigh) - aLow + 1;

  for var i := 0 to Pred(aCount) do
    Result.fItems[i] := integer(Int64(aLow) + Trunc(System.Random * range));
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Random<T>(const aLow, aHigh, aCount: integer; const aFunc: TConstFunc<integer, T>): TSequence<T>;
begin
  Ensure.IsTrue(aLow <= aHigh, 'Invalid random range error')
        .IsTrue(aCount >= 0, 'Invalid count error')
        .IsTrue(Assigned(aFunc), 'Function not assigned error');

  SetLength(Result.fItems, aCount);

  var range := Int64(aHigh) - aLow + 1;

  for var i := 0 to Pred(aCount) do
    Result.fItems[i] := aFunc(integer(Int64(aLow) + Trunc(System.Random * range)));
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Random<T>(const aSource: array of T; const aCount: integer): TSequence<T>;
begin
  Ensure.IsTrue(aCount >= 0, 'Invalid count error')
        .IsTrue((aCount = 0) or (Length(aSource) > 0), 'Empty source error');

  SetLength(Result.fItems, aCount);

  var count := Length(aSource);

  for var i := 0 to Pred(aCount) do
    Result.fItems[i] := aSource[System.Random(count)];
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Random<T>(const aSource: TSource<T>; const aCount: integer): TSequence<T>;
begin
  Ensure.IsTrue(aCount >= 0, 'Invalid count error')
        .IsTrue((aCount = 0) or aSource.HasItems, 'Empty source error');

  SetLength(Result.fItems, aCount);

  var count := aSource.Count;

  for var i := 0 to Pred(aCount) do
    Result.fItems[i] := aSource[System.Random(count)];
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Reduce<T, R>(const aSource: TSource<T>; const aSeed: R; const aFunc: TConstFunc<R, T, R>): R;
begin
  Ensure.IsTrue(Assigned(aFunc), 'Reducer is nil');

  Result := aSeed;

  for var i := 0 to Pred(aSource.Count) do
    Result := aFunc(Result, aSource[i]);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Reduce<T, R>(const aSource: array of T; const aSeed: R; const aFunc: TConstFunc<R, T, R>): R;
begin
  Ensure.IsTrue(Assigned(aFunc), 'Reducer is nil');

  Result := aSeed;

  for var i := 0 to High(aSource) do
    Result := aFunc(Result, aSource[i]);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Reduce<T>(const aSource: TSource<T>; const aFunc: TConstFunc<T, T, T>): TOption<T>;
begin
  Ensure.IsTrue(Assigned(aFunc), 'Reducer is nil');

  if aSource.IsEmpty then
  begin
    Result.SetNone;
    Exit;
  end;

  var accumulator := aSource[0];

  for var i := 1 to Pred(aSource.Count) do
    accumulator := aFunc(accumulator, aSource[i]);

  Result.SetSome(accumulator);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Reduce<T>(const aSource: array of T; const aFunc: TConstFunc<T, T, T>): TOption<T>;
begin
  Ensure.IsTrue(Assigned(aFunc), 'Reducer is nil');

  if Length(aSource) = 0 then
  begin
    Result.SetNone;
    Exit;
  end;

  var accumulator := aSource[0];

  for var i := 1 to High(aSource) do
    accumulator := aFunc(accumulator, aSource[i]);

  Result.SetSome(accumulator);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Reject<T>(const aSource: TSource<T>; const aPredicate: TConstPredicate<T>): TSequence<T>;
begin
  Ensure.IsTrue(Assigned(aPredicate), 'Predicate is nil');

  SetLength(Result.fItems, aSource.Count);

  var count := 0;

  for var i := 0 to Pred(aSource.Count) do
  begin
    var item := aSource[i];

    if not aPredicate(item) then
    begin
      Result.fItems[count] := item;
      Inc(count);
    end;
  end;

  SetLength(Result.fItems, count);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Reject<T>(const aSource: array of T; const aPredicate: TConstPredicate<T>): TSequence<T>;
begin
  Ensure.IsTrue(Assigned(aPredicate), 'Predicate is nil');

  SetLength(Result.fItems, Length(aSource));

  var count := 0;

  for var i := 0 to High(aSource) do
  begin
    if not aPredicate(aSource[i]) then
    begin
      Result.fItems[count] := aSource[i];
      Inc(count);
    end;
  end;

  SetLength(Result.fItems, count);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Replace<T>(
  const aSource: TSource<T>;
  const aOldValue, aNewValue: T;
  const aComparer: IEqualityComparer<T>): TSequence<T>;
begin
  var comparer := aComparer;

  if not Assigned(comparer) then
    comparer := TEqualityComparer<T>.Default;

  var items: TArray<T>;
  SetLength(items,aSource.Count);

  for var i := 0 to aSource.High do
  begin
    var item := aSource[i];

    if comparer.Equals(item,aOldValue) then
      items[i] := aNewValue
    else
      items[i] := item;
  end;

  Result.fItems := items;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.ReplaceIf<T>(
  const aSource: TSource<T>;
  const aPredicate: TConstPredicate<T>;
  const aValue: T): TSequence<T>;
begin
  Ensure.IsTrue(Assigned(aPredicate),'Predicate must be assigned');

  var items: TArray<T>;
  SetLength(items,aSource.Count);

  for var i := 0 to aSource.High do
  begin
    var item := aSource[i];

    if aPredicate(item) then
      items[i] := aValue
    else
      items[i] := item;
  end;

  Result.fItems := items;
end;

{----------------------------------------------------------------------------------------------------------------------}
class procedure TCx.ReplaceIfIn<T>(const aSource: TSlice<T>; const aPredicate: TConstPredicate<T>; const aValue: T);
begin
  Ensure.IsTrue(Assigned(aPredicate), 'Predicate is nil');

  if aSource.IsEmpty then exit;

  var value := aValue;

  for var i := aSource.Low to aSource.High do
    if aPredicate(aSource[i]) then
      aSource[i] := value;
end;

{----------------------------------------------------------------------------------------------------------------------}
class procedure TCx.ReplaceIn<T>(const aSource: TSlice<T>; const aOldValue, aNewValue: T; const aComparer: IEqualityComparer<T>);
begin
  if aSource.IsEmpty then exit;

  var comparer := TLx.Ensure<T>(aComparer);
  var oldValue := aOldValue;
  var newValue := aNewValue;

  for var i := aSource.Low to aSource.High do
    if comparer.Equals(aSource[i], oldValue) then
      aSource[i] := newValue;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Reverse<T>(const aSource: TSource<T>): TSequence<T>;
begin
  var count := aSource.Count;

  SetLength(Result.fItems, count);

  var Last := Pred(count);

  for var i := 0 to Last do
    Result.fItems[i] := aSource[Last - i];
end;

{----------------------------------------------------------------------------------------------------------------------}
class procedure TCx.ReverseForEach<T>(const aSource: TSource<T>; const aAction: TConstProc<T>);
begin
  Ensure.IsTrue(Assigned(aAction), 'Action is nil');

  for var i := Pred(aSource.Count) downto 0 do
    aAction(aSource[i]);
end;

{----------------------------------------------------------------------------------------------------------------------}
class procedure TCx.ReverseIn<T>(const aSource: TSlice<T>);
begin
  var Last := Pred(aSource.Count);

  for var i := 0 to Pred(aSource.Count div 2) do
  begin
    var item := aSource[i];

    aSource[i] := aSource[Last - i];
    aSource[Last - i] := item;
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.RightJoin<T,U,K,R>(
  const aSource: TSource<T>;
  const aOther: TSource<U>;
  const aKeySelector: TConstFunc<T,K>;
  const aOtherKeySelector: TConstFunc<U,K>;
  const aResultSelector: TConstFunc<TOption<T>,U,R>;
  const aComparer: IEqualityComparer<K>): TSequence<R>;
begin
  Ensure.IsTrue(Assigned(aKeySelector), 'KeySelector is nil')
        .IsTrue(Assigned(aOtherKeySelector), 'OtherKeySelector is nil')
        .IsTrue(Assigned(aResultSelector), 'ResultSelector is nil');

  Result := TCx.LeftJoin<U,T,K,R>(
    aOther,
    aSource,
    aOtherKeySelector,
    aKeySelector,
    function(const aItem: U; const aMatch: TOption<T>): R
    begin
      Result := aResultSelector(aMatch, aItem);
    end,
    aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Rotate<T>(const aSource: TSource<T>; const aOffset: integer): TSequence<T>;
begin
  var count := aSource.Count;

  SetLength(Result.fItems, count);

  if count = 0 then exit;

  var offset := NormaliseOffset(count, aOffset);
  var index := 0;

  for var i := offset to Pred(count) do
  begin
    Result.fItems[index] := aSource[i];
    Inc(index);
  end;

  for var i := 0 to Pred(offset) do
  begin
    Result.fItems[index] := aSource[i];
    Inc(index);
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
class procedure TCx.RotateIn<T>(const aSource: TSlice<T>; const aOffset: integer);
begin
  var count := aSource.Count;

  if count <= 1 then exit;

  var offset := NormaliseOffset(count, aOffset);

  if offset = 0 then exit;

  ReverseIn<T>(Slice<T>(aSource, 0, offset));
  ReverseIn<T>(Slice<T>(aSource, offset));
  ReverseIn<T>(aSource);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Sample<T>(const aSource: TSource<T>; const aCount: integer): TSequence<T>;
begin
  var count := aSource.Count;

  Ensure.IsTrue(aCount >= 0, 'Invalid count error')
        .IsTrue(aCount <= count, 'Insufficient source items error');

  SetLength(Result.fItems, aCount);

  if aCount = 0 then exit;

  var indices := CreateIndices(count);

  for var i := 0 to Pred(aCount) do
  begin
    var idx := i + System.Random(count - i);

    Result.fItems[i] := aSource[indices[idx]];
    indices[idx] := indices[i];
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Sample<T>(const aSource: array of T; const aCount: integer): TSequence<T>;
begin
  var count := Length(aSource);

  Ensure.IsTrue(aCount >= 0, 'Invalid count error')
        .IsTrue(aCount <= count, 'Insufficient source items error');

  SetLength(Result.fItems, aCount);

  if aCount = 0 then exit;

  var indices := CreateIndices(count);

  for var i := 0 to Pred(aCount) do
  begin
    var idx := i + System.Random(count - i);

    Result.fItems[i] := aSource[indices[idx]];
    indices[idx] := indices[i];
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Scan<T, R>(
  const aSource: TSource<T>;
  const aSeed: R;
  const aFunc: TConstFunc<R, T, R>): TSequence<R>;
begin
  Ensure.IsTrue(Assigned(aFunc), 'Reducer is nil');
  Ensure.IsTrue(aSource.Count < MaxInt, 'Result count exceeds MaxInt');

  SetLength(Result.fItems, Succ(aSource.Count));
  Result.fItems[0] := aSeed;

  for var i := 0 to Pred(aSource.Count) do
    Result.fItems[Succ(i)] := aFunc(Result.fItems[i], aSource[i]);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Scan<T, R>(
  const aSource: array of T;
  const aSeed: R;
  const aFunc: TConstFunc<R, T, R>): TSequence<R>;
begin
  Ensure.IsTrue(Assigned(aFunc), 'Reducer is nil');
  Ensure.IsTrue(Length(aSource) < MaxInt, 'Result count exceeds MaxInt');

  SetLength(Result.fItems, Succ(Length(aSource)));
  Result.fItems[0] := aSeed;

  for var i := 0 to High(aSource) do
    Result.fItems[Succ(i)] := aFunc(Result.fItems[i], aSource[i]);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Scan<T>(const aSource: TSource<T>; const aFunc: TConstFunc<T, T, T>): TSequence<T>;
begin
  Ensure.IsTrue(Assigned(aFunc), 'Reducer is nil');

  SetLength(Result.fItems, aSource.Count);

  if aSource.IsEmpty then exit;

  Result.fItems[0] := aSource[0];

  for var i := 1 to Pred(aSource.Count) do
    Result.fItems[i] := aFunc(Result.fItems[Pred(i)], aSource[i]);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Scan<T>(const aSource: array of T; const aFunc: TConstFunc<T, T, T>): TSequence<T>;
begin
  Ensure.IsTrue(Assigned(aFunc), 'Reducer is nil');

  SetLength(Result.fItems, Length(aSource));

  if Length(aSource) = 0 then exit;

  Result.fItems[0] := aSource[0];

  for var i := 1 to High(aSource) do
    Result.fItems[i] := aFunc(Result.fItems[Pred(i)], aSource[i]);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Select<T>(const aSource: TSource<T>; const aPredicate: TConstPredicate<T>): TSequence<T>;
begin
  Ensure.IsTrue(Assigned(aPredicate), 'Predicate not assigned error');

  SetLength(Result.fItems, aSource.Count);

  var count := 0;

  for var i := 0 to Pred(aSource.Count) do
  begin
    var item := aSource[i];

    if aPredicate(item) then
    begin
      Result.fItems[count] := item;
      Inc(count);
    end;
  end;

  if count <> Length(Result.fItems) then
    SetLength(Result.fItems, count);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Select<T>(const aSource: array of T; const aPredicate: TConstPredicate<T>): TSequence<T>;
begin
  Ensure.IsTrue(Assigned(aPredicate), 'Predicate not assigned error');

  SetLength(Result.fItems, Length(aSource));

  var count := 0;

  for var i := 0 to High(aSource) do
  begin
    if aPredicate(aSource[i]) then
    begin
      Result.fItems[count] := aSource[i];
      Inc(count);
    end;
  end;

  if count <> Length(Result.fItems) then
    SetLength(Result.fItems, count);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.SemiJoin<T,U,K>(
  const aSource: TSource<T>;
  const aOther: TSource<U>;
  const aKeySelector: TConstFunc<T,K>;
  const aOtherKeySelector: TConstFunc<U,K>;
  const aComparer: IEqualityComparer<K>): TSequence<T>;
begin
  Ensure.IsTrue(Assigned(aKeySelector), 'KeySelector is nil')
        .IsTrue(Assigned(aOtherKeySelector), 'OtherKeySelector is nil');

  var count := aSource.Count;
  var otherCount := aOther.Count;

  if (count = 0) or (otherCount = 0) then
  begin
    Result.Use(nil);
    exit;
  end;

  var scope: TScope;

  var keys := scope.Owns(TDictionary<K,byte>.Create(TLx.Ensure<K>(aComparer)));

  for var i := 0 to Pred(otherCount) do
    keys.TryAdd(aOtherKeySelector(aOther[i]), 0);

  var items: TArray<T>;
  SetLength(items, count);

  var index := 0;

  for var i := 0 to Pred(count) do
  begin
    var item := aSource[i];

    if keys.ContainsKey(aKeySelector(item)) then
    begin
      items[index] := item;
      Inc(index);
    end;
  end;

  SetLength(items, index);

  Result.Use(items);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Sequence<T>(const aSource: TSource<T>; const aStartIndex, aLength: integer): TSequence<T>;
begin
  if (aSource.Count = 0) or (aLength <= 0) then
  begin
    Result.fItems := nil;
    exit;
  end;

  var startIndex := aStartIndex;
  var count := aLength;

  NormaliseRange(aSource.Count, startIndex, count);

  if (startIndex = 0) and (count = aSource.Count) then
  begin
    Result.fItems := aSource.ToArray;
    exit;
  end;

  SetLength(Result.fItems, count);

  for var i := 0 to Pred(count) do
    Result.fItems[i] := aSource[startIndex + i];
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Sequence<T>(const aSource: TSource<T>; const aIndices: array of integer): TSequence<T>;
begin
  var items: TArray<T>;
  SetLength(items, Length(aIndices));

  for var i := 0 to High(aIndices) do
    items[i] := aSource[aIndices[i]];

  Result.fItems := items;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.SequenceEqual<T>(const aFirst, aSecond: TSource<T>;  const aComparer: IEqualityComparer<T>): boolean;
begin
  if aFirst.Count <> aSecond.Count then
    exit(false);

  var comparer := TLx.Ensure<T>(aComparer);

  for var i := 0 to Pred(aFirst.Count) do
    if not comparer.Equals(aFirst[i], aSecond[i]) then
      exit(false);

  Result := true;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.SequenceEqual<T>(const aFirst, aSecond: array of T; const aComparer: IEqualityComparer<T>): boolean;
begin
  if Length(aFirst) <> Length(aSecond) then
    exit(false);

  var comparer := TLx.Ensure<T>(aComparer);

  for var i := 0 to High(aFirst) do
    if not comparer.Equals(aFirst[i], aSecond[i]) then
      exit(false);

  Result := true;
end;

{----------------------------------------------------------------------------------------------------------------------}
class procedure TCx.ShiftLeftIn<T>(const aSource: TSlice<T>; const aOffset: integer; const aValue: T);
begin
  Ensure.IsTrue(aOffset >= 0, 'Offset must be non-negative');

  if aSource.IsEmpty or (aOffset = 0) then exit;

  if aOffset >= aSource.Count then
  begin
    FillIn<T>(aSource, aValue);
    exit;
  end;

  var value := aValue;
  var remaining := aSource.Count - aOffset;

  for var i := 0 to Pred(remaining) do
    aSource[i] := aSource[i + aOffset];

  for var i := remaining to aSource.High do
    aSource[i] := value;
end;

{----------------------------------------------------------------------------------------------------------------------}
class procedure TCx.ShiftRightIn<T>(const aSource: TSlice<T>; const aOffset: integer; const aValue: T);
begin
  Ensure.IsTrue(aOffset >= 0, 'Offset must be non-negative');

  if aSource.IsEmpty or (aOffset = 0) then exit;

  if aOffset >= aSource.Count then
  begin
    FillIn<T>(aSource, aValue);
    exit;
  end;

  var value := aValue;

  for var i := aSource.High downto aOffset do
    aSource[i] := aSource[i - aOffset];

  for var i := 0 to Pred(aOffset) do
    aSource[i] := value;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Single<T>(const aSource: TSource<T>): TOption<T>;
begin
  if aSource.Count = 1 then
    Result.SetSome(aSource[0])
  else
    Result.SetNone;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Single<T>(const aSource: TSource<T>; const aPredicate: TConstPredicate<T>): TOption<T>;
begin
  Ensure.IsTrue(Assigned(aPredicate), 'Predicate is nil');

  Result.SetNone;

  for var i := 0 to Pred(aSource.Count) do
  begin
    var item := aSource[i];

    if aPredicate(item) then
    begin
      if Result.IsSome then
      begin
        Result.SetNone;
        exit;
      end;

      Result.SetSome(item);
    end;
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Single<T>(const aSource: array of T; const aPredicate: TConstPredicate<T>): TOption<T>;
begin
  Ensure.IsTrue(Assigned(aPredicate), 'Predicate is nil');

  Result.SetNone;

  for var i := 0 to High(aSource) do
  begin
    var item := aSource[i];

    if aPredicate(item) then
    begin
      if Result.IsSome then
      begin
        Result.SetNone;
        exit;
      end;

      Result.SetSome(item);
    end;
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Shuffle<T>(const aSource: TSource<T>): TSequence<T>;
begin
  Result.fItems := aSource.ToArray;
  ShuffleItems<T>(Result.fItems);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Shuffle<T>(const aSource: array of T): TSequence<T>;
begin
  Result.fItems := TLx.Arr<T>(aSource);
  ShuffleItems<T>(Result.fItems);
end;

{----------------------------------------------------------------------------------------------------------------------}
class procedure TCx.ShuffleIn<T>(const aSource: TSlice<T>);
begin
  for var i := Pred(aSource.Count) downto 1 do
  begin
    var idx := System.Random(Succ(i));

    if idx <> i then
    begin
      var item := aSource[i];

      aSource[i] := aSource[idx];
      aSource[idx] := item;
    end;
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Skip<T>(const aSource: TSource<T>; const aCount: integer): TSequence<T>;
begin
  Ensure.IsTrue(aCount >= 0, 'Count cannot be negative');

  var offset := Min(aCount, aSource.Count);
  var count := aSource.Count - offset;

  SetLength(Result.fItems, count);

  for var i := 0 to Pred(count) do
    Result.fItems[i] := aSource[offset + i];
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.SkipLast<T>(const aSource: TSource<T>; const aCount: integer): TSequence<T>;
begin
  Ensure.IsTrue(aCount >= 0, 'Count cannot be negative');

  Result := Take<T>(aSource, Max(0, aSource.Count - aCount));
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.SkipUntil<T>(const aSource: TSource<T>; const aPredicate: TConstPredicate<T>): TSequence<T>;
begin
  Ensure.IsTrue(Assigned(aPredicate), 'Predicate is nil');

  var count := 0;

  for var i := 0 to Pred(aSource.Count) do
  begin
    if aPredicate(aSource[i]) then Break;

    Inc(count);
  end;

  Result := Skip<T>(aSource, count);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.SkipUntil<T>(const aSource: array of T; const aPredicate: TConstPredicate<T>): TSequence<T>;
begin
  Ensure.IsTrue(Assigned(aPredicate), 'Predicate is nil');

  var count := 0;

  for var i := 0 to High(aSource) do
  begin
    if aPredicate(aSource[i]) then Break;

    Inc(count);
  end;

  Result := Skip<T>(aSource, count);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.SkipWhile<T>(const aSource: TSource<T>; const aPredicate: TConstPredicate<T>): TSequence<T>;
begin
  Ensure.IsTrue(Assigned(aPredicate), 'Predicate is nil');

  var count := 0;

  for var i := 0 to Pred(aSource.Count) do
  begin
    if not aPredicate(aSource[i]) then
      Break;

    Inc(count);
  end;

  Result := Skip<T>(aSource, count);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.SkipWhile<T>(const aSource: array of T; const aPredicate: TConstPredicate<T>): TSequence<T>;
begin
  Ensure.IsTrue(Assigned(aPredicate), 'Predicate is nil');

  var count := 0;

  for var i := 0 to High(aSource) do
  begin
    if not aPredicate(aSource[i]) then
      Break;

    Inc(count);
  end;

  Result := Skip<T>(aSource, count);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Slice<T>(const aSource: TSlice<T>; const aStartIndex, aLength: integer): TSlice<T>;
begin
  if (aSource.Count = 0) or (aLength <= 0) then
  begin
    Result.Clear;
    exit;
  end;

  var startIndex := aStartIndex;
  var count := aLength;

  NormaliseRange(aSource.Count, startIndex, count);

  if count = 0 then
  begin
    Result.Clear;
    exit;
  end;

  Result := aSource;

  if (startIndex = 0) and (count = aSource.Count) then exit;

  Result.fSourceLow := aSource.fSourceLow + startIndex;
  Result.fSourceHigh := Result.fSourceLow + Pred(count);
  Result.fCount := count;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Span<T>(const aSource: TSource<T>; const aStartIndex, aLength: integer): TSpan<T>;
begin
  var startIndex := aStartIndex;
  var count := aLength;

  NormaliseRange(aSource.Count, startIndex, count);

  if count = 0 then
  begin
    Result.Clear;
    exit;
  end;

  Result := aSource.ToSpan;

  Inc(Result.fSourceLow, startIndex);
  Result.fSourceHigh := Result.fSourceLow + Pred(count);
  Result.fCount := count;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.SplitAt<T>(const aSource: TSource<T>; const aIndex: integer): TSplit<T>;
begin
  Ensure.IsTrue(aIndex >= 0, 'Index must be >= 0');

  var count := aSource.Count;
  var cut := Min(aIndex, count);

  SetLength(Result.Left.fItems, cut);
  SetLength(Result.Right.fItems, count - cut);

  for var i := 0 to Pred(cut) do
    Result.Left.fItems[i] := aSource[i];

  for var i := cut to Pred(count) do
    Result.Right.fItems[i - cut] := aSource[i];
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.SplitWhen<T>(const aSource: TSpan<T>; const aPredicate: TConstPredicate<T,T>): TSequence<TSpan<T>>;
begin
  Ensure.IsTrue(Assigned(aPredicate),'Predicate must be assigned');

  if aSource.IsEmpty then
  begin
    Result.fItems := nil;
    exit;
  end;

  var groups: TArray<TSpan<T>>;
  var capacity := Min(8,aSource.Count);

  SetLength(groups,capacity);

  var count := 0;
  var start := 0;
  var previous := aSource[0];

  for var i := 1 to aSource.High do
  begin
    var item := aSource[i];

    if aPredicate(previous,item) then
    begin
      groups[count] := aSource.SubSpan(start,i - start);
      Inc(count);
      start := i;

      if count = capacity then
      begin
        if capacity > aSource.Count div 2 then
          capacity := aSource.Count
        else
          capacity := capacity * 2;

        SetLength(groups,capacity);
      end;
    end;

    previous := item;
  end;

  groups[count] := aSource.SubSpan(start,aSource.Count - start);
  Inc(count);

  SetLength(groups,count);

  Result.fItems := groups;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Sort<T>(const aSource: TSource<T>; const aComparer: IComparer<T>): TSequence<T>;
begin
  Result.fItems := aSource.ToArray;

  if Length(Result.fItems) > 1 then
    TArray.Sort<T>(Result.fItems, TLx.Ensure<T>(aComparer));
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Sort<T>(const aSource: array of T; const aComparer: IComparer<T>): TSequence<T>;
begin
  Result.fItems := TLx.Arr<T>(aSource);

  if Length(Result.fItems) > 1 then
    TArray.Sort<T>(Result.fItems, TLx.Ensure<T>(aComparer));
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.SortBy<T,K>(
  const aSource: TSource<T>;
  const aKeySelector: TConstFunc<T,K>;
  const aComparer: IComparer<K>): TSequence<T>;
begin
  var indices := SortIndicesBy<T,K>(aSource,aKeySelector,aComparer);

  Result := TCx.Sequence<T>(aSource,indices);
end;

{----------------------------------------------------------------------------------------------------------------------}
class procedure TCx.SortByIn<T,K>(
  const aSource: TSlice<T>;
  const aKeySelector: TConstFunc<T,K>;
  const aComparer: IComparer<K>);
begin
  var indices := SortIndicesBy<T,K>(aSource,aKeySelector,aComparer);

  if aSource.Count <= 1 then exit;

  var items := aSource.ToArray;

  for var i := aSource.Low to aSource.High do
    if indices[i] <> i then
      aSource[i] := items[indices[i]];
end;

{----------------------------------------------------------------------------------------------------------------------}
class procedure TCx.SortIn<T>(const aSource: TSlice<T>; const aComparer: IComparer<T>);
begin
  if aSource.Count < 2 then Exit;

  var comparer := TLx.Ensure<T>(aComparer);

  var items: TArray<T>;

  case aSource.fSource of
    idxArray:
    begin
      items := aSource.fArray;

      TArray.Sort<T>(
        items,
        comparer,
        aSource.fSourceLow,
        aSource.Count);
    end;

    idxList:
    begin
      items := aSource.ToArray;

      TArray.Sort<T>(items, comparer);

      for var i := 0 to High(items) do
        aSource.fList[aSource.fSourceLow + i] := items[i];
    end;
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.StableSort<T>(const aSource: TSource<T>; const aComparer: IComparer<T>): TSequence<T>;
begin
  var count := aSource.Count;

  if count <= 1 then
  begin
    Result.Use(aSource.ToArray);
    exit;
  end;

  var comparer := TLx.Ensure<T>(aComparer);
  var source := aSource;

  var indices: TArray<integer>;
  SetLength(indices, count);

  for var i := 0 to Pred(count) do
    indices[i] := i;

  TArray.Sort<integer>(
    indices,
    TComparer<integer>.Construct(
      function(const aLeft, aRight: integer): integer
      begin
        Result := comparer.Compare(
          source[aLeft], source[aRight]);

        if Result = 0 then
          Result := aLeft - aRight;
      end));

  Result := TCx.Sequence<T>(aSource, indices);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.StartsWith<T>(const aSource, aPattern: TSpan<T>; const aComparer: IEqualityComparer<T>): boolean;
begin
  if aPattern.IsEmpty then exit(true);

  if aPattern.Count > aSource.Count then exit(false);

  Result := SequenceEqual<T>(aSource.SubSpan(0, aPattern.Count), aPattern, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Sum(const aSource: TSource<integer>): Int64;
begin
  Result := 0;

  for var i := 0 to Pred(aSource.Count) do
    Result := Result + aSource[i];
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Sum(const aSource: array of integer): Int64;
begin
  Result := 0;

  for var i := 0 to High(aSource) do
    Result := Result + aSource[i];
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Sum(const aSource: TSource<double>): double;
begin
  Result := 0;

  for var i := 0 to Pred(aSource.Count) do
    Result := Result + aSource[i];
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Sum(const aSource: array of double): double;
begin
  Result := 0;

  for var i := 0 to High(aSource) do
    Result := Result + aSource[i];
end;

{----------------------------------------------------------------------------------------------------------------------}
class procedure TCx.SwapIn<T>(const aSource: TSlice<T>; const aFirst, aSecond: integer);
begin
  Ensure.IsTrue((aFirst >= 0) and (aFirst < aSource.Count), 'First index out of range');
  Ensure.IsTrue((aSecond >= 0) and (aSecond < aSource.Count), 'Second index out of range');

  if aFirst = aSecond then
    Exit;

  var item := aSource[aFirst];

  aSource[aFirst] := aSource[aSecond];
  aSource[aSecond] := item;
end;

{----------------------------------------------------------------------------------------------------------------------}
class procedure TCx.SwapRangesIn<T>(const aSource: TSlice<T>; const aFirstIndex, aSecondIndex, aLength: integer);
begin
  Ensure.IsTrue(aLength >= 0, 'Length must be non-negative');

  Ensure.IsTrue(aLength <= aSource.Count, 'Length exceeds slice count');

  var lastStart := aSource.Count - aLength;

  Ensure.IsTrue((aFirstIndex >= 0) and (aFirstIndex <= lastStart), 'First range out of bounds');

  Ensure.IsTrue((aSecondIndex >= 0) and (aSecondIndex <= lastStart), 'Second range out of bounds');

  if (aLength = 0) or (aFirstIndex = aSecondIndex) then exit;

  Ensure.IsTrue(Abs(aFirstIndex - aSecondIndex) >= aLength, 'Ranges must not overlap');

  for var i := 0 to Pred(aLength) do
  begin
    var firstIndex := aFirstIndex + i;
    var secondIndex := aSecondIndex + i;

    var item := aSource[firstIndex];
    aSource[firstIndex] := aSource[secondIndex];
    aSource[secondIndex] := item;
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.SymmetricDifference<T>(
  const aFirst, aSecond: TSource<T>;
  const aComparer: IEqualityComparer<T>): TSequence<T>;
const
  Emitted = 0;
  FirstOnly = 1;
  SecondOnly = 2;
  Both = 3;
begin
  var firstCount := aFirst.Count;
  var secondCount := aSecond.Count;

  Ensure.IsTrue(Int64(firstCount) + secondCount <= MaxInt,
    'Combined count exceeds maximum supported count');

  SetLength(Result.fItems, firstCount + secondCount);

  if Length(Result.fItems) = 0 then exit;

  var scope: TScope;
  var membership := scope.Owns(TDictionary<T, Byte>.Create(TLx.Ensure<T>(aComparer)));

  for var i := 0 to Pred(firstCount) do
    membership.TryAdd(aFirst[i], FirstOnly);

  var state: Byte;

  for var i := 0 to Pred(secondCount) do
  begin
    var item := aSecond[i];

    if membership.TryGetValue(item, state) then
    begin
      if state = FirstOnly then
        membership[item] := Both;
    end
    else
      membership.Add(item, SecondOnly);
  end;

  var count := 0;

  for var i := 0 to Pred(firstCount) do
  begin
    var item := aFirst[i];

    if membership[item] = FirstOnly then
    begin
      Result.fItems[count] := item;
      Inc(count);
      membership[item] := Emitted;
    end;
  end;

  for var i := 0 to Pred(secondCount) do
  begin
    var item := aSecond[i];

    if membership[item] = SecondOnly then
    begin
      Result.fItems[count] := item;
      Inc(count);
      membership[item] := Emitted;
    end;
  end;

  SetLength(Result.fItems, count);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.SymmetricDifference<T>(
  const aFirst: TSource<T>;
  const aSecond: array of T;
  const aComparer: IEqualityComparer<T>): TSequence<T>;
const
  Emitted = 0;
  FirstOnly = 1;
  SecondOnly = 2;
  Both = 3;
begin
  var firstCount := aFirst.Count;
  var secondCount := Length(aSecond);

  Ensure.IsTrue(Int64(firstCount) + secondCount <= MaxInt,
    'Combined count exceeds maximum supported count');

  SetLength(Result.fItems, firstCount + secondCount);

  if Length(Result.fItems) = 0 then exit;

  var scope: TScope;
  var membership := scope.Owns(TDictionary<T, Byte>.Create(TLx.Ensure<T>(aComparer)));

  for var i := 0 to Pred(firstCount) do
    membership.TryAdd(aFirst[i], FirstOnly);

  var state: Byte;

  for var i := 0 to Pred(secondCount) do
  begin
    if membership.TryGetValue(aSecond[i], state) then
    begin
      if state = FirstOnly then
        membership[aSecond[i]] := Both;
    end
    else
      membership.Add(aSecond[i], SecondOnly);
  end;

  var count := 0;

  for var i := 0 to Pred(firstCount) do
  begin
    var item := aFirst[i];

    if membership[item] = FirstOnly then
    begin
      Result.fItems[count] := item;
      Inc(count);
      membership[item] := Emitted;
    end;
  end;

  for var i := 0 to Pred(secondCount) do
  begin
    if membership[aSecond[i]] = SecondOnly then
    begin
      Result.fItems[count] := aSecond[i];
      Inc(count);
      membership[aSecond[i]] := Emitted;
    end;
  end;

  SetLength(Result.fItems, count);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.SymmetricDifference<T>(
  const aFirst: array of T;
  const aSecond: TSource<T>;
  const aComparer: IEqualityComparer<T>): TSequence<T>;
const
  Emitted = 0;
  FirstOnly = 1;
  SecondOnly = 2;
  Both = 3;
begin
  var firstCount := Length(aFirst);
  var secondCount := aSecond.Count;

  Ensure.IsTrue(Int64(firstCount) + secondCount <= MaxInt,
    'Combined count exceeds maximum supported count');

  SetLength(Result.fItems, firstCount + secondCount);

  if Length(Result.fItems) = 0 then exit;

  var scope: TScope;
  var membership := scope.Owns(TDictionary<T, Byte>.Create(TLx.Ensure<T>(aComparer)));

  for var i := 0 to Pred(firstCount) do
    membership.TryAdd(aFirst[i], FirstOnly);

  var state: Byte;

  for var i := 0 to Pred(secondCount) do
  begin
    var item := aSecond[i];

    if membership.TryGetValue(item, state) then
    begin
      if state = FirstOnly then
        membership[item] := Both;
    end
    else
      membership.Add(item, SecondOnly);
  end;

  var count := 0;

  for var i := 0 to Pred(firstCount) do
  begin
    if membership[aFirst[i]] = FirstOnly then
    begin
      Result.fItems[count] := aFirst[i];
      Inc(count);
      membership[aFirst[i]] := Emitted;
    end;
  end;

  for var i := 0 to Pred(secondCount) do
  begin
    var item := aSecond[i];

    if membership[item] = SecondOnly then
    begin
      Result.fItems[count] := item;
      Inc(count);
      membership[item] := Emitted;
    end;
  end;

  SetLength(Result.fItems, count);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.SymmetricDifferenceBy<T, K>(
  const aFirst, aSecond: TSource<T>;
  const aKeySelector: TConstFunc<T, K>;
  const aComparer: IEqualityComparer<K>): TSequence<T>;
begin
  Ensure.IsTrue(Assigned(aKeySelector), 'KeySelector is nil');

  var firstCount := aFirst.Count;
  var secondCount := aSecond.Count;

  Ensure.IsTrue(Int64(firstCount) + secondCount <= MaxInt, 'Combined count exceeds maximum supported count');

  var total := firstCount + secondCount;

  if total = 0 then
  begin
    Result.Use(nil);
    exit;
  end;

  var scope: TScope;

  var keys := scope.Owns(TDictionary<K, integer>.Create(TLx.Ensure<K>(aComparer)));

  var items: TArray<T>;
  var excluded: TArray<boolean>;

  SetLength(items, total);
  SetLength(excluded, total);

  var count := 0;

  // Collect distinct first-source representatives.

  for var i := 0 to Pred(firstCount) do
  begin
    var item := aFirst[i];
    var key := aKeySelector(item);

    if keys.TryAdd(key, count) then
    begin
      items[count] := item;
      Inc(count);
    end;
  end;

  var boundary := count;

  // Collect second-source representatives and exclude shared keys.

  for var i := 0 to Pred(secondCount) do
  begin
    var item := aSecond[i];
    var key := aKeySelector(item);

    var index: integer;

    if keys.TryGetValue(key, index) then
    begin
      if index < boundary then
        excluded[index] := true;
    end
    else
    begin
      keys.Add(key, count);
      items[count] := item;
      Inc(count);
    end;
  end;

  // Compact the surviving representatives.

  var writeIndex := 0;

  for var i := 0 to Pred(count) do
    if not excluded[i] then
    begin
      if writeIndex <> i then
        items[writeIndex] := items[i];

      Inc(writeIndex);
    end;

  SetLength(items, writeIndex);
  Result.Use(items);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Take<T>(const aSource: TSource<T>; const aCount: integer): TSequence<T>;
begin
  Ensure.IsTrue(aCount >= 0, 'Count cannot be negative');

  var count := Min(aCount, aSource.Count);

  SetLength(Result.fItems, count);

  for var i := 0 to Pred(count) do
    Result.fItems[i] := aSource[i];
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.TakeLast<T>(const aSource: TSource<T>; const aCount: integer): TSequence<T>;
begin
  Ensure.IsTrue(aCount >= 0, 'Count cannot be negative');

  Result := Skip<T>(aSource, Max(0, aSource.Count - aCount));
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.TakeUntil<T>(const aSource: TSource<T>; const aPredicate: TConstPredicate<T>): TSequence<T>;
begin
  Ensure.IsTrue(Assigned(aPredicate), 'Predicate is nil');

  var count := 0;

  for var i := 0 to Pred(aSource.Count) do
  begin
    if aPredicate(aSource[i]) then Break;

    Inc(count);
  end;

  Result := Take<T>(aSource, count);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.TakeUntil<T>(const aSource: array of T; const aPredicate: TConstPredicate<T>): TSequence<T>;
begin
  Ensure.IsTrue(Assigned(aPredicate), 'Predicate is nil');

  var count := 0;

  for var i := 0 to High(aSource) do
  begin
    if aPredicate(aSource[i]) then Break;

    Inc(count);
  end;

  Result := Take<T>(aSource, count);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.TakeWhile<T>(const aSource: TSource<T>; const aPredicate: TConstPredicate<T>): TSequence<T>;
begin
  Ensure.IsTrue(Assigned(aPredicate), 'Predicate is nil');

  var count := 0;

  for var i := 0 to Pred(aSource.Count) do
  begin
    if not aPredicate(aSource[i]) then
      Break;

    Inc(count);
  end;

  Result := Take<T>(aSource, count);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.TakeWhile<T>(const aSource: array of T; const aPredicate: TConstPredicate<T>): TSequence<T>;
begin
  Ensure.IsTrue(Assigned(aPredicate), 'Predicate is nil');

  var count := 0;

  for var i := 0 to High(aSource) do
  begin
    if not aPredicate(aSource[i]) then
      Break;

    Inc(count);
  end;

  Result := Take<T>(aSource, count);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Times<T>(const aCount: integer; const aValue: T): TSequence<T>;
begin
  Ensure.IsTrue(aCount >= 0, 'Invalid count error');

  SetLength(Result.fItems, aCount);

  for var i := 0 to Pred(aCount) do
    Result.fItems[i] := aValue;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Times<T>(const aCount: integer; const aFunc: TConstFunc<integer, T>): TSequence<T>;
begin
  Ensure.IsTrue(aCount >= 0, 'Invalid count error')
        .IsTrue(Assigned(aFunc), 'Function not assigned error');

  SetLength(Result.fItems, aCount);

  for var i := 0 to Pred(aCount) do
    Result.fItems[i] := aFunc(i);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Times<T>(const aCount: integer; const aFunc: TConstFunc<T>): TSequence<T>;
begin
  Ensure.IsTrue(aCount >= 0, 'Invalid count error')
        .IsTrue(Assigned(aFunc), 'Function not assigned error');

  SetLength(Result.fItems, aCount);

  for var i := 0 to Pred(aCount) do
    Result.fItems[i] := aFunc();
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.TopN<T>(
  const aSource: TSource<T>;
  const aCount: integer;
  const aComparer: IComparer<T>): TSequence<T>;
begin
  Result := SelectN<T>(aSource, aCount, true, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.TopNBy<T, K>(
  const aSource: TSource<T>;
  const aCount: integer;
  const aKeySelector: TConstFunc<T, K>;
  const aComparer: IComparer<K>): TSequence<T>;
begin
  Result := SelectNBy<T, K>(aSource, aCount, aKeySelector, true, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Unfold<S, T>(const aSeed: S; const aFunc: TUnfoldFunc<S, T>): TSequence<T>;
begin
  Ensure.IsTrue(Assigned(aFunc), 'Generator is nil');

  var state := aSeed;
  var count := 0;
  var capacity := 0;

  Result.fItems := nil;

  while True do
  begin
    var item := aFunc(state);

    if item.IsNone then break;

    Ensure.IsTrue(count < MaxInt, 'Result count exceeds MaxInt');

    if count = capacity then
    begin
      capacity := integer(Min(Int64(MaxInt), Max(Int64(4), Int64(capacity) * 2)));

      SetLength(Result.fItems, capacity);
    end;

    Result.fItems[count] := item.Value;
    Inc(count);
  end;

  SetLength(Result.fItems, count);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Union<T>(const aFirst, aSecond: TSource<T>; const aComparer: IEqualityComparer<T>): TSequence<T>;
begin
  var firstCount := aFirst.Count;
  var secondCount := aSecond.Count;

  Ensure.IsTrue(Int64(firstCount) + secondCount <= MaxInt, 'Combined count exceeds maximum supported count');

  SetLength(Result.fItems, firstCount + secondCount);

  if Length(Result.fItems) = 0 then exit;

  var scope: TScope;
  var seen := scope.Owns(
    TDictionary<T, Byte>.Create(TLx.Ensure<T>(aComparer)));

  var count := 0;

  for var i := 0 to Pred(firstCount) do
  begin
    var item := aFirst[i];

    if seen.TryAdd(item, 0) then
    begin
      Result.fItems[count] := item;
      Inc(count);
    end;
  end;

  for var i := 0 to Pred(secondCount) do
  begin
    var item := aSecond[i];

    if seen.TryAdd(item, 0) then
    begin
      Result.fItems[count] := item;
      Inc(count);
    end;
  end;

  SetLength(Result.fItems, count);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Union<T>(
  const aFirst: TSource<T>;
  const aSecond: array of T;
  const aComparer: IEqualityComparer<T>): TSequence<T>;
begin
  var firstCount := aFirst.Count;
  var secondCount := Length(aSecond);

  Ensure.IsTrue(Int64(firstCount) + secondCount <= MaxInt, 'Combined count exceeds maximum supported count');

  SetLength(Result.fItems, firstCount + secondCount);

  if Length(Result.fItems) = 0 then exit;

  var scope: TScope;
  var seen := scope.Owns(TDictionary<T, Byte>.Create(TLx.Ensure<T>(aComparer)));

  var count := 0;

  for var i := 0 to Pred(firstCount) do
  begin
    var item := aFirst[i];

    if seen.TryAdd(item, 0) then
    begin
      Result.fItems[count] := item;
      Inc(count);
    end;
  end;

  for var i := 0 to Pred(secondCount) do
  begin
    if seen.TryAdd(aSecond[i], 0) then
    begin
      Result.fItems[count] := aSecond[i];
      Inc(count);
    end;
  end;

  SetLength(Result.fItems, count);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Union<T>(
  const aFirst: array of T;
  const aSecond: TSource<T>;
  const aComparer: IEqualityComparer<T>): TSequence<T>;
begin
  var firstCount := Length(aFirst);
  var secondCount := aSecond.Count;

  Ensure.IsTrue(Int64(firstCount) + secondCount <= MaxInt, 'Combined count exceeds maximum supported count');

  SetLength(Result.fItems, firstCount + secondCount);

  if Length(Result.fItems) = 0 then exit;

  var scope: TScope;
  var seen := scope.Owns(TDictionary<T, Byte>.Create(TLx.Ensure<T>(aComparer)));

  var count := 0;

  for var i := 0 to Pred(firstCount) do
  begin
    if seen.TryAdd(aFirst[i], 0) then
    begin
      Result.fItems[count] := aFirst[i];
      Inc(count);
    end;
  end;

  for var i := 0 to Pred(secondCount) do
  begin
    var item := aSecond[i];

    if seen.TryAdd(item, 0) then
    begin
      Result.fItems[count] := item;
      Inc(count);
    end;
  end;

  SetLength(Result.fItems, count);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.UnionBy<T, K>(
  const aFirst, aSecond: TSource<T>;
  const aKeySelector: TConstFunc<T, K>;
  const aComparer: IEqualityComparer<K>): TSequence<T>;
begin
  Ensure.IsTrue(Assigned(aKeySelector), 'KeySelector is nil');

  var firstCount  := aFirst.Count;
  var secondCount := aSecond.Count;

  Ensure.IsTrue(Int64(firstCount) + secondCount <= MaxInt, 'Combined count exceeds maximum supported count');

  var total := firstCount + secondCount;

  if total = 0 then
  begin
    Result.Use(nil);
    exit;
  end;

  var scope: TScope;

  var seen := scope.Owns(TDictionary<K, byte>.Create(TLx.Ensure<K>(aComparer)));

  var items: TArray<T>;
  SetLength(items, total);

  var count := 0;

  for var i := 0 to Pred(firstCount) do
  begin
    var item := aFirst[i];
    var key  := aKeySelector(item);

    if seen.TryAdd(key, 0) then
    begin
      items[count] := item;
      Inc(count);
    end;
  end;

  for var i := 0 to Pred(secondCount) do
  begin
    var item := aSecond[i];
    var key  := aKeySelector(item);

    if seen.TryAdd(key, 0) then
    begin
      items[count] := item;
      Inc(count);
    end;
  end;

  SetLength(items, count);
  Result.Use(items);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Unzip<T,U>(const aSource: TSource<TPair<T,U>>): TUnzip<T,U>;
begin
  var left: TArray<T>;
  var right: TArray<U>;

  SetLength(left,aSource.Count);
  SetLength(right,aSource.Count);

  for var i := aSource.Low to aSource.High do
  begin
    var pair := aSource[i];

    left[i] := pair.Key;
    right[i] := pair.Value;
  end;

  Result.Left.fItems := left;
  Result.Right.fItems := right;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.UpperBound<T>(const aSource: TSource<T>; const aItem: T; const aComparer: IComparer<T>): integer;
begin
  var lower := 0;
  var upper := aSource.Count;

  if upper = 0 then exit(0);

  var comparer := TLx.Ensure<T>(aComparer);

  while lower < upper do
  begin
    var middle := lower + (upper - lower) div 2;

    if comparer.Compare(aSource[middle], aItem) <= 0 then
      lower := Succ(middle)
    else
      upper := middle;
  end;

  Result := lower;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.UpperBoundBy<T, K>(
  const aSource: TSource<T>;
  const aKey: K;
  const aKeySelector: TConstFunc<T, K>;
  const aComparer: IComparer<K>): integer;
begin
  Ensure.IsTrue(Assigned(aKeySelector), 'KeySelector is nil');

  var lower := 0;
  var upper := aSource.Count;

  if upper = 0 then exit(0);

  var comparer := TLx.Ensure<K>(aComparer);

  while lower < upper do
  begin
    var middle := lower + (upper - lower) div 2;

    if comparer.Compare(aKeySelector(aSource[middle]), aKey) <= 0 then
      lower := Succ(middle)
    else
      upper := middle;
  end;

  Result := lower;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Window<T>(
  const aSource: TSpan<T>;
  const aSize, aStep: integer;
  const aPartial: boolean): TSequence<TSpan<T>>;
begin
  Ensure.IsTrue(aSize > 0, 'Window size must be positive')
        .IsTrue(aStep > 0, 'Window step must be positive');

  var sourceCount := aSource.Count;

  if (sourceCount = 0) or (not aPartial and (aSize > sourceCount)) then
  begin
    Result.fItems := nil;
    exit;
  end;

  var count: integer;

  if aPartial then
    count := Pred(sourceCount) div aStep + 1
  else
    count := (sourceCount - aSize) div aStep + 1;

  SetLength(Result.fItems, count);

  for var i := 0 to Pred(count) do
  begin
    var offset := i * aStep;
    var size := Min(aSize, sourceCount - offset);
    var window := aSource;

    window.fSourceLow := aSource.fSourceLow + offset;
    window.fSourceHigh := window.fSourceLow + Pred(size);
    window.fCount := size;

    Result.fItems[i] := window;
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Zip<T, U, R>(
  const aFirst: TSource<T>;
  const aSecond: TSource<U>;
  const aFunc: TConstFunc<T, U, R>): TSequence<R>;
begin
  Ensure.IsTrue(Assigned(aFunc), 'Projection is nil');

  var count := Min(aFirst.Count, aSecond.Count);
  SetLength(Result.fItems, count);

  for var i := 0 to Pred(count) do
    Result.fItems[i] := aFunc(aFirst[i], aSecond[i]);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCx.Zip<T, U, R>(
  const aFirst: array of T;
  const aSecond: array of U;
  const aFunc: TConstFunc<T, U, R>): TSequence<R>;
begin
  Ensure.IsTrue(Assigned(aFunc), 'Projection is nil');

  var count := Min(Length(aFirst), Length(aSecond));
  SetLength(Result.fItems, count);

  for var i := 0 to Pred(count) do
    Result.fItems[i] := aFunc(aFirst[i], aSecond[i]);
end;

end.
