@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ZSD_SR_BilltoParty'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZSD_SR_BilltoParty
as select from  I_BillingDocumentPartner as a 
                  left outer join I_Address_2  as b on( b.AddressID = a.AddressID )
                  left outer join I_Customer  as c on( c.Customer = a.Customer )
                  left outer join I_RegionText  as d on( d.Region = b.Region and d.Language = $session.system_language and d.Country = b.Country )
                  left outer join I_AddressEmailAddress_2 as e on ( e.AddressID = a.AddressID and e.AddressPersonID = a.AddressPersonID )                   
                  
{ key a.BillingDocument,
  key a.Customer,
  key a.AddressID,
      concat(b.OrganizationName1,concat( b.OrganizationName2 ,concat( b.OrganizationName3,b.OrganizationName3  ))) as BillToName,
concat(b.HouseNumber,concat( b.StreetName ,concat( b.StreetPrefixName1,concat(b.StreetPrefixName1 ,concat(b.StreetSuffixName1,concat(b.StreetSuffixName1 ,b.VillageName ))) ))) as billToadd,
      b.Region, 
      b.HouseNumber,   
      b.CityName, 
      b.PostalCode,  
      b.DistrictName,
      b.Country,   
      c.Customer as c_cust,
      c.TaxNumber3,
      d.RegionName, 
      e.EmailAddress as billtoemail,
      c.FreeDefinedAttribute01
}
where ( a.PartnerFunction = 'RE' )
