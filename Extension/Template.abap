// ============================================================================
// Type       : extension (classic extend view + append)
// Context    : reusable pattern
// Lifecycle  : CLASSIC BUT STILL RELEVANT. Classic extend view with a DDIC
//              append; a view entity base uses extend view entity instead.
// Extension  :   (extend view <StandardView> with <ZAppendName>)
// Module     :
// Business Object :
// ----------------------------------------------------------------------------
// Description
//
// Fields Added
//
// Associations Used
//
// Common Use Cases
//
// VERSION-DEPENDENT: extensibility of the target view
//   Check that the target view is released for extension in your system, and
//   whether "extend view entity" applies instead of the classic append below.
// ============================================================================

@AbapCatalog.sqlViewAppendName: 'ZSM_SQ_'

@EndUserText.label: '<StandardView> Extend View'

extend view <StandardView> with ZSM_XV_

// Declare additional associations here if the fields you need are not
// reachable through the extended view's own associations.

{
  // At least one element is required - an empty append does not activate.
}
