@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Eway Portal Print'
@Metadata.ignorePropagatedAnnotations: true
define view entity zeway_portalprint
  with parameters
    p_vbeln : vbeln
  as select distinct from zeway_table as a
  inner join ZIRN_TOKEN( p_bil: $parameters.p_vbeln ) as  b on ( b.BillingDocument = a.docno and b.CompanyCode = a.bukrs )
{
  key a.bukrs   as Bukrs,
  key a.doctyp  as Doctyp,
  key a.docno   as Docno,
  key a.gjahr   as Gjahr,
  key a.ebillno as Ebillno,
      a.status  as Status,
      b.gstno as Gstno,
      b.id as ID,
      b.password as Password,
      b.token as Token
}
where
  $parameters.p_vbeln = a.docno
