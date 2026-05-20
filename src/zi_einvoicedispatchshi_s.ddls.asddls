@EndUserText.label: 'Einvoice Dispatch Shipping Point TMG-SD'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@ObjectModel.semanticKey: [ 'SingletonID' ]
@UI: {
  headerInfo: {
    typeName: 'EinvoiceDispatchAll'
  }
}
define root view entity ZI_EinvoiceDispatchShi_S
  as select from I_Language
    left outer join I_CstmBizConfignLastChgd on I_CstmBizConfignLastChgd.ViewEntityName = 'ZI_EINVOICEDISPATCHSHI'
  association [0..*] to I_ABAPTransportRequestText as _ABAPTransportRequestText on $projection.TransportRequestID = _ABAPTransportRequestText.TransportRequestID
  composition [0..*] of ZI_EinvoiceDispatchShi as _EinvoiceDispatchShi
{
  @UI.facet: [ {
    id: 'ZI_EinvoiceDispatchShi', 
    purpose: #STANDARD, 
    type: #LINEITEM_REFERENCE, 
    label: 'Einvoice Dispatch Shipping Point TMG-SD', 
    position: 1 , 
    targetElement: '_EinvoiceDispatchShi'
  } ]
  @UI.lineItem: [ {
    position: 1 
  } ]
  key 1 as SingletonID,
  _EinvoiceDispatchShi,
  @UI.hidden: true
  I_CstmBizConfignLastChgd.LastChangedDateTime as LastChangedAtMax,
  @ObjectModel.text.association: '_ABAPTransportRequestText'
  @UI.identification: [ {
    position: 1 , 
    type: #WITH_INTENT_BASED_NAVIGATION, 
    semanticObjectAction: 'manage'
  } ]
  @Consumption.semanticObject: 'CustomizingTransport'
  cast( '' as SXCO_TRANSPORT) as TransportRequestID,
  _ABAPTransportRequestText
}
where I_Language.Language = $session.system_language
