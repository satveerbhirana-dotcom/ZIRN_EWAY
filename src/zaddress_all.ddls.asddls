@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Address For ALL Party'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZADDRESS_ALL
  as select from I_Address_2 as a
  association [0..*] to I_RegionText                   as c_ on  a.Region    = c_.Region
                                                             and c_.Country  = a.Country
                                                             and c_.Language = 'E'
  association [0..*] to I_AddrCurDfltMobilePhoneNumber as E_ on  (
      E_.AddressID = a.AddressID
    )
  association [0..*] to I_CountryText                  as f_ on  a.Country   = f_.Country
                                                             and f_.Language = 'E'
{
  key a.AddressID,
      a.AddressPersonID,
      a.AddressRepresentationCode,
      a.AddressObjectType,
      a.CorrespondenceLanguage,
      a.PrfrdCommMediumType,
      a.AddresseeFullName,
      a.PersonGivenName,
      a.PersonFamilyName,
      a.OrganizationName1,
      a.OrganizationName2,
      a.OrganizationName3,
      a.OrganizationName4,
      a.AddressSearchTerm1,
      a.AddressSearchTerm2,
      a.CityNumber,
      a.CityName,
      a.DistrictName,
      a.VillageName,
      a.PostalCode,
      a.CompanyPostalCode,
      a.Street,
      a.StreetName,
      a.StreetAddrNonDeliverableReason,
      a.StreetPrefixName1,
      a.StreetPrefixName2,
      a.StreetSuffixName1,
      a.StreetSuffixName2,
      a.HouseNumber,
      a.HouseNumberSupplementText,
      a.Building,
      a.Floor,
      a.RoomNumber,
      a.Country,
      a.Region,
      a.FormOfAddress,
      a.TaxJurisdiction,
      a.TransportZone,
      a.POBox,
      a.POBoxAddrNonDeliverableReason,
      a.POBoxIsWithoutNumber,
      a.POBoxPostalCode,
      a.POBoxLobbyName,
      a.POBoxDeviatingCityName,
      a.POBoxDeviatingCityCode,
      a.POBoxDeviatingRegion,
      a.POBoxDeviatingCountry,
      a.CareOfName,
      a.DeliveryServiceTypeCode,
      a.DeliveryServiceNumber,
      a.AddressTimeZone,
      a.SecondaryRegion,
      a.SecondaryRegionName,
      a.TertiaryRegion,
      a.TertiaryRegionName,
      a.RegionalStructureCheckStatus,
      a.AddressGroup,
      a.DistrictNumber,
      a.Village,
      a.RegionalStructureGroup,
      a.AddressCreatedByUser,
      a.AddressCreatedOnDateTime,
      a.AddressChangedByUser,
      a.AddressChangedOnDateTime,
      c_.RegionName,
      E_.PhoneAreaCodeSubscriberNumber as MOB_NO,
      upper( f_.CountryName )          as CountryName


}
