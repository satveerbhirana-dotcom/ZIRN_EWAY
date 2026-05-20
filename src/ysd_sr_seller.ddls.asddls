@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Seller report'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity YSD_SR_SELLER
  as select from    I_BillingDocumentItem as a
    left outer join I_Plant               as AA on(
      a.Plant = AA.Plant
    )
    left outer join I_Address_2           as b  on(
       b.AddressID = AA.AddressID
     )
    left outer join I_RegionText          as d  on(
       d.Region       = b.Region
       and d.Language = 'E'
       and d.Country  = 'IN'
     )


{
  key a.BillingDocument,
  key a.BillingDocumentItem,
  key AA.AddressID,
      AA.PlantName                                                                                                                                                                    as SELLToName,
      b.HouseNumber                                                                                                                                                                   as SELLTOHOUSE,
      concat(b.HouseNumber,concat( b.StreetName ,concat( b.StreetPrefixName1,concat(b.StreetPrefixName1 ,concat(b.StreetSuffixName1,concat(b.StreetSuffixName1 ,b.VillageName ))) ))) as SELLToadd,
      b.Region                                                                                                                                                                        as SELLTOREGION,
      b.CityName                                                                                                                                                                      as SELLTOCITY,
      b.DistrictName                                                                                                                                                                  as SELLTODISTRICT,
      b.PostalCode                                                                                                                                                                    as SELLTOPOSTAL,
      b.Country                                                                                                                                                                       as SELLTOCOUNTRY,
      b.Region                                                                                                                                                                        as SELLTOREGNAME
}
