@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Sold to party'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZSD_SOLDTOPARTY_CDS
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
    left outer join I_AddressEmailAddress_2 as e on ( e.AddressID = a.AddressID 
     and e.AddressPersonID = b.AddressPersonID )
{
  key a.BillingDocument,
  key a.Customer as SOLDTOCUST,
  key a.AddressID,
      concat(b.OrganizationName1,concat( b.OrganizationName2 ,concat( b.OrganizationName3,b.OrganizationName3  )))                                                                    as SOLDToName,
      concat(b.HouseNumber,concat( b.StreetName ,concat( b.StreetPrefixName1,concat(b.StreetPrefixName1 ,concat(b.StreetSuffixName1,concat(b.StreetSuffixName1 ,b.VillageName ))) ))) as SOLDToadd,
      b.Region                                                                                                                                                                        as SOLDTOREGION,
      b.HouseNumber                                                                                                                                                                   as SOLDTOHOUSE,
      b.CityName                                                                                                                                                                      as SOLDTOCITY,
      b.DistrictName                                                                                                                                                                  as SOLDTODISTRICT,
      b.PostalCode                                                                                                                                                                    as SOLDTOPOSTAL,
      b.Country,
      c.TaxNumber3                                                                                                                                                                    as SOLDTOTAXNUM,
      d.RegionName                                                                                                                                                                    as SOLDTOREGNAME,
      e.EmailAddress as soldtoemail
} where a.PartnerFunction = 'AG'
