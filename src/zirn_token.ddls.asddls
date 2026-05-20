@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'IRN ID Password For Token Generation'
@Metadata.ignorePropagatedAnnotations: true
/*+[hideWarning] { "IDS" : [ "KEY_CHECK" ]  } */
define view entity ZIRN_TOKEN
with parameters
p_bil : vbeln
 as select from I_BillingDocumentItem as a
 inner join  zirn_gst_id_pass as b on ( b.companycode = a.CompanyCode and  b.plant = a.Plant )
{
    key a.BillingDocument,
    key a.Plant ,
    key a.CompanyCode,
        b.gstno,
        b.id,
        b.password,
        b.token,
        b.logicalsystem
        
}
where a.BillingDocument = $parameters.p_bil
union
select from I_OperationalAcctgDocItem as a
 inner join  zirn_gst_id_pass as b on ( b.companycode = a.CompanyCode and  b.plant = a.BusinessPlace )
{
    key a.AccountingDocument as  BillingDocument,
    key a.BusinessPlace as  Plant ,
    key a.CompanyCode,
        b.gstno,
        b.id,
        b.password,
        b.token,
        b.logicalsystem
        
}
where a.AccountingDocument = $parameters.p_bil
