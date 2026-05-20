@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Eway Bill Bill To Party Cds'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZEWAY_BILLTOPARTY
with parameters
p_function : abap.char(2)
 as select from  I_BillingDocumentPartner as a 
association [1..1] to I_Customer   as c on ( $projection.Customer = c.Customer   and c.Language = $session.system_language )
association[0..1] to I_RegionText  as d on ( $projection.Statecode = d.Region and $projection.country = d.Country and d.Language = $session.system_language  )
{ 
key $session.client as clnt,
key a.BillingDocument,
key a.Customer,
key a.PartnerFunction,
concat( c._AddressRepresentation.OrganizationName1 , concat( c._AddressRepresentation.OrganizationName2 ,concat( c._AddressRepresentation.OrganizationName3,c._AddressRepresentation.OrganizationName3  ))) as BillLGLNAME,
concat(c._AddressRepresentation.OrganizationName1,concat( c._AddressRepresentation.OrganizationName2 ,concat( c._AddressRepresentation.OrganizationName3,c._AddressRepresentation.OrganizationName3  ))) as BillTRDNAME,
concat(c._AddressRepresentation.HouseNumber,concat( c._AddressRepresentation.StreetName ,concat( c._AddressRepresentation.StreetPrefixName1,concat(c._AddressRepresentation.StreetPrefixName1 ,'' )))) as ADDRESS1,
c._AddressRepresentation.Region  as Statecode,
c._AddressRepresentation.CityName as Location, 
c._AddressRepresentation.PostalCode  as Pin,
c.TaxNumber3 as Gstin,
c._AddressRepresentation.Country,
d
}
where a.PartnerFunction = $parameters.p_function
group by
   a.BillingDocument,
    a.Customer,
    a.PartnerFunction,
    c._AddressRepresentation.OrganizationName1,
    c._AddressRepresentation.OrganizationName2,
    c._AddressRepresentation.OrganizationName3,
    c._AddressRepresentation.HouseNumber,
    c._AddressRepresentation.StreetName,
    c._AddressRepresentation.StreetPrefixName1,
    c._AddressRepresentation.Region,
    c._AddressRepresentation.CityName,
    c._AddressRepresentation.PostalCode,
    c.TaxNumber3,
    c._AddressRepresentation.Country
