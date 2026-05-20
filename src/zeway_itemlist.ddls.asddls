@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Eway Bill Item List documents'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZEWAY_ITEMLIST as select from I_BillingDocumentItem as a
inner join I_Product as b on ( b.Product = a.Product )
left outer join zmat_destmg as c on ( b.Product = lpad( c.material, 18,'0' ) )
inner join I_ProductPlantBasic as d on ( d.Product = a.Material and d.Plant = a.Plant )
left outer join zunit_measuretmg as e on ( e.unit = a.BillingQuantityUnit )
{
   key $session.client as clnt,
   key a.BillingDocument ,
   key a.BillingDocumentItem,
   key a.Material as Prodname,
   case 
    when b.ProductType = 'ZFRT' or b.ProductType = 'ZHLB'
     then c.customermaterialdec
     else a.BillingDocumentItemText end as ProdDesc,
    d.ConsumptionTaxCtrlCode as Hsncode ,
    cast(a.BillingQuantity as abap.dec(13,3)) as qty,
    case 
       when e.irn_unit != ''
       then e.irn_unit
       else a.BillingQuantityUnit end as unit
}
group by
a.BillingDocument,
a.BillingDocumentItem,
    a.Material,
    b.ProductType,
    c.customermaterialdec,
    a.BillingDocumentItemText,
    d.ConsumptionTaxCtrlCode,
    a.BillingQuantity,
    e.irn_unit,
    a.BillingQuantityUnit
