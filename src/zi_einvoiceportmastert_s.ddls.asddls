@EndUserText.label: 'E-Invoice Port Master Table Singleton'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@ObjectModel.semanticKey: [ 'SingletonID' ]
@UI: {
  headerInfo: {
    typeName: 'EInvoicePortMastAll'
  }
}
define root view entity ZI_EInvoicePortMasterT_S
  as select from I_Language
    left outer join I_CstmBizConfignLastChgd on I_CstmBizConfignLastChgd.ViewEntityName = 'ZI_EINVOICEPORTMASTERT'
  association [0..*] to I_ABAPTransportRequestText as _ABAPTransportRequestText on $projection.TransportRequestID = _ABAPTransportRequestText.TransportRequestID
  composition [0..*] of ZI_EInvoicePortMasterT as _EInvoicePortMasterT
{
  @UI.facet: [ {
    id: 'ZI_EInvoicePortMasterT', 
    purpose: #STANDARD, 
    type: #LINEITEM_REFERENCE, 
    label: 'E-Invoice Port Master Table', 
    position: 1 , 
    targetElement: '_EInvoicePortMasterT'
  } ]
  @UI.lineItem: [ {
    position: 1 
  } ]
  key 1 as SingletonID,
  _EInvoicePortMasterT,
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
