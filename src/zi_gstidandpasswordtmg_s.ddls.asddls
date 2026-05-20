@EndUserText.label: 'GST ID and Password TMG Singleton'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@ObjectModel.semanticKey: [ 'SingletonID' ]
@UI: {
  headerInfo: {
    typeName: 'GstIdAndPasswordAll'
  }
}
define root view entity ZI_GstIdAndPasswordTmg_S
  as select from I_Language
    left outer join I_CstmBizConfignLastChgd on I_CstmBizConfignLastChgd.ViewEntityName = 'ZI_GSTIDANDPASSWORDTMG'
  association [0..*] to I_ABAPTransportRequestText as _ABAPTransportRequestText on $projection.TransportRequestID = _ABAPTransportRequestText.TransportRequestID
  composition [0..*] of ZI_GstIdAndPasswordTmg as _GstIdAndPasswordTmg
{
  @UI.facet: [ {
    id: 'ZI_GstIdAndPasswordTmg', 
    purpose: #STANDARD, 
    type: #LINEITEM_REFERENCE, 
    label: 'EInvoice GSTIN ID And Password TMG', 
    position: 1 , 
    targetElement: '_GstIdAndPasswordTmg'
  } ]
  @UI.lineItem: [ {
    position: 1 
  } ]
  key 1 as SingletonID,
  _GstIdAndPasswordTmg,
  @UI.hidden: true
  I_CstmBizConfignLastChgd.LastChangedDateTime as LastChangedAtMax,
  @ObjectModel.text.association: '_ABAPTransportRequestText'
  @UI.identification: [ {
    position: 1 , 
    type: #WITH_INTENT_BASED_NAVIGATION, 
    semanticObjectAction: 'manage'
  } ]
  @Consumption.semanticObject: 'CustomizingTransport'
  cast( '' as sxco_transport) as TransportRequestID,
  _ABAPTransportRequestText
}
where I_Language.Language = $session.system_language
