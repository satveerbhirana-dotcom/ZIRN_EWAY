@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Plant Address New'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZSD_PLANT_ADDRESS_SHIPPOINT
  as select from I_Plant as A
  association [0..1] to I_Address_2 as ADD on A.AddressID = ADD.AddressID
{
  key
   A.Plant,
   A.PlantName, 
   case A.Plant when '1100'
      then '08AAGCK7380J1Z2'
      when '2100'
      then '08AAKCK1357R1ZT'
      else '' end as Plant_GSTIN 
      
      
      
      
//        a~plant ,
//      a~plantname ,
//      a~addresseefullname ,
//      a~city ,
//      a~regcode ,
//      a~streete ,
//      a~post
      
}
