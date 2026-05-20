@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Eway Bill  Party Details'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZEWAY_Partydetails
with parameters
p_function : abap.char(2)
 as select from ZEWAY_BILLTOPARTY( p_function: $parameters.p_function )
{
    key clnt,
    key BillingDocument,
    key Customer,
    BillLGLNAME,
    BillTRDNAME,
    ADDRESS1,
    Statecode,
    Location,
    Pin,
    Gstin,
    Country,
    d.RegionName
}
group by
    clnt,
    BillingDocument,
    Customer,
    BillLGLNAME,
    BillTRDNAME,
    ADDRESS1,
    Statecode,
    Location,
    Pin,
    Gstin,
    Country,
    d.RegionName

