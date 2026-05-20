@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Ship TO party Address form Delivery'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZDEL_SHIPTO_ADD
  as select from    I_SDDocumentPartner as a
    left outer join ZADDRESS_ALL        as B on(
      B.AddressID = a.AddressID
    )
//  association [0..*] to I_Customer                  as c on  c.Country   = f_.Country
//                                                             and f_.Language = 'E'
    
{
  key  a.SDDocument,
  key  a.PartnerFunction,
       a.Customer,
       a.Supplier,
       a.AddressID,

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
       B.AddressChangedOnDateTime ,
       B.RegionName ,
       B.MOB_NO ,
       B.CountryName
}

where
  a.PartnerFunction = 'WE'
  
  
