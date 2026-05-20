@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Transporter Data'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZSD_Transporter
  as select from    I_BillingDocumentPartner as a
    left outer join I_Address_2              as b on(
      b.AddressID = a.AddressID
    )
    left outer join I_Supplier               as c on(
      c.Supplier = a.Supplier
    )
    left outer join I_RegionText             as d on(
      d.Region       = b.Region
      and d.Language = 'E'
      and d.Country  = 'IN'
    )

{
  key a.BillingDocument,
  key a.Supplier,
  key a.AddressID,
      concat(b.OrganizationName1,concat( b.OrganizationName2 ,concat( b.OrganizationName3,b.OrganizationName3  )))                                                                    as Transportername,
      concat(b.HouseNumber,concat( b.StreetName ,concat( b.StreetPrefixName1,concat(b.StreetPrefixName1 ,concat(b.StreetSuffixName1,concat(b.StreetSuffixName1 ,b.VillageName ))) ))) as Transporteradd,
      b.Region,
      b.CityName,
      b.PostalCode,
      c.TaxNumber3,
      d.RegionName
}
where
  a.PartnerFunction = 'Z5'
