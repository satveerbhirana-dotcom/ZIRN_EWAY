@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ZSOLDTO'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZSOLDTO
  as select from I_BillingDocumentPartnerBasic as A
    inner join   I_Address_2                   as B on A.AddressID = B.AddressID
  association [0..*] to I_RegionText                   as c_ on  B.Region    = c_.Region
                                                             and c_.Country  = 'IN'
                                                             and c_.Language = 'E'
  association [0..*] to I_Customer                     as D_ on  A.Customer = D_.Customer
  association [0..*] to I_AddrCurDfltMobilePhoneNumber as E_ on  (
      E_.AddressID = A.AddressID
    )
{
  key A.BillingDocument,
      A.Customer,
      D_.CustomerName,
      D_.TaxNumber3,
      substring( D_.TaxNumber3 , 3 , 10 ) as panno,

      B.AddressID,
      B.AddressPersonID,
      B.AddressRepresentationCode,
      B.AddressObjectType,
      B.CorrespondenceLanguage,
      B.PrfrdCommMediumType,
      B.AddresseeFullName,
      B.PersonGivenName,
      B.PersonFamilyName,
      B.OrganizationName1,
      B.OrganizationName2,
      B.OrganizationName3,
      B.OrganizationName4,
      B.AddressSearchTerm1,
      B.AddressSearchTerm2,
      B.CityNumber,
      B.CityName,
      B.DistrictName,
      B.VillageName,
      B.PostalCode,
      B.CompanyPostalCode,
      B.Street,
      B.StreetName,
      B.StreetAddrNonDeliverableReason,
      B.StreetPrefixName1,
      B.StreetPrefixName2,
      B.StreetSuffixName1,
      B.StreetSuffixName2,
      B.HouseNumber,
      B.HouseNumberSupplementText,
      B.Building,
      B.Floor,
      B.RoomNumber,
      B.Country,
      B.Region,
      B.FormOfAddress,
      B.TaxJurisdiction,
      B.TransportZone,
      B.POBox,
      B.POBoxAddrNonDeliverableReason,
      B.POBoxIsWithoutNumber,
      B.POBoxPostalCode,
      B.POBoxLobbyName,
      B.POBoxDeviatingCityName,
      B.POBoxDeviatingCityCode,
      B.POBoxDeviatingRegion,
      B.POBoxDeviatingCountry,
      B.CareOfName,
      B.DeliveryServiceTypeCode,
      B.DeliveryServiceNumber,
      B.AddressTimeZone,
      B.SecondaryRegion,
      B.SecondaryRegionName,
      B.TertiaryRegion,
      B.TertiaryRegionName,
      B.RegionalStructureCheckStatus,
      B.AddressGroup,
      B.DistrictNumber,
      B.Village,
      B.RegionalStructureGroup,
      B.AddressCreatedByUser,
      B.AddressCreatedOnDateTime,
      B.AddressChangedByUser,
      B.AddressChangedOnDateTime,
      c_.RegionName,
      E_.PhoneAreaCodeSubscriberNumber    as MOB_NO
}
where
  A.PartnerFunction = 'AG'
