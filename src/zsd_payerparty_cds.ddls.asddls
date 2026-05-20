@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PAYER'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZSD_PAYERPARTY_CDS
  as select from    I_BillingDocumentPartner as a
    left outer join I_Address_2              as b on(
      b.AddressID = a.AddressID
    )
    left outer join I_Customer               as c on(
      c.Customer = a.Customer
    )
    left outer join I_RegionText             as d on(
      d.Region       = b.Region
      and d.Language = $session.system_language
      and d.Country  = b.Country
    )
{
  key a.BillingDocument,
  key a.Customer                                                                                                                                                                      as PAYERCUST,
  key a.AddressID,
      concat(b.OrganizationName1,concat( b.OrganizationName2 ,concat( b.OrganizationName3,b.OrganizationName3  )))                                                                    as PAYERToName,
      concat(b.HouseNumber,concat( b.StreetName ,concat( b.StreetPrefixName1,concat(b.StreetPrefixName1 ,concat(b.StreetSuffixName1,concat(b.StreetSuffixName1 ,b.VillageName ))) ))) as PAYERadd,
      b.Region                                                                                                                                                                        as PAYERRegion,
      b.HouseNumber                                                                                                                                                                   as PAYERHOUSE,
      b.CityName                                                                                                                                                                      as PAYERCITY,
      b.DistrictName                                                                                                                                                                  as PAYERDISTRICT,
      b.PostalCode                                                                                                                                                                    as PAYERPOSTAL,
      c.TaxNumber3                                                                                                                                                                    as PAYERTAX,
      d.RegionName                                                                                                                                                                    as PAYERRegionNAME,
      d.Country as PAYERcountry
}
where
  a.PartnerFunction = 'RG'
