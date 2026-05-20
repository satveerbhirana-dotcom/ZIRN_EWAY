@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ZSD_SR_ShipToParty'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZYY1_SR_ShipToParty as select from  ZSD_SR_ShipToParty as A
left outer join I_BillingDocumentBasic as B on ( B.BillingDocument = A.BillingDocument )
left outer join zship_add_tab as C on ( C.customr_code = A.Customer )
left outer join I_RegionText  as d on( d.Region = C.regioncode and d.Language = 'E' and d.Country = A.Country  )
                  
{ key A.BillingDocument,
  key A.AddressID,
  key A.Customer as S_Customer,
      A.ShipToParty as S_ShipToParty,
      A.ShipToadd as S_ShipToadd,
      case
      when A.TaxNumber3 is not initial
      then left( A.TaxNumber3, 2 )
      else 
      A.Region end as S_Region,
      A.CityName as S_CityName,
      A.PostalCode as S_PostalCode,
      A.RegionName as S_RegionName ,
      A.HouseNumber,
      A.DistrictName,
      A.Country, 
      A.TaxNumber3 as TaxNumber3
        
}
