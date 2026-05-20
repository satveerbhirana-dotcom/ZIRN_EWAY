CLASS zewaybill_tb DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
  INTERFACES : if_amdp_marker_hdb .
  class-METHODS : get_ewaybill for table function ZTB_EWAYBILL.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZEWAYBILL_TB IMPLEMENTATION.


  METHOD get_ewaybill BY DATABASE FUNCTION FOR HDB
         LANGUAGE SQLSCRIPT
         OPTIONS READ-ONLY
         USING  ZEWAYBILL_DOCS ZEWAY_Partydetails zdb_plantadd_tmg ZBUSINESSPLACE
                   ZEWAY_ITEMLIST ZEWAYSUMCONITEMS ZEWAY_PRCGHED  zexp_transname Zexp_Conewaybil zeway_table ZDISPATCH_DETAILS
                   zmat_destmg  zirn_gst_id_pass ZDEL_TRANSPNAME zbil_docheadeway zeway_disp_customer zeway_disp_supplier.
DECLARE lv_sysid NVARCHAR(20);

lv_sysid = RIGHT(SESSION_CONTEXT('APPLICATION') , 3);

ittab =   SELECT DISTINCT  -- Only Header data
          a.Clnt as client,
          a.billingdocument as documentnumber,
            case
             when a.billingdocumenttype = 'JSN'  THEN 'CHL'
                WHEN a.billingdocumenttype = 'F8'   THEN 'CHL'
                WHEN a.billingdocumenttype = 'F2'   THEN 'INV'
                WHEN a.billingdocumenttype = 'JSTO' THEN 'INV'
                WHEN a.billingdocumenttype = 'CBRE' THEN 'INV'
                ELSE ''
                END                       AS documenttype,
          a.documentdate,
            case
             when a.billingdocumenttype = 'CBRE' THEN 'Inward'
                ELSE 'Outward'
                END                       AS supplytype,
                CASE
                when a.deliverydocumenttype = 'JNL' OR a.deliverydocumenttype = 'NL'
            THEN 'OWN_USE'
          WHEN a.billingdocumenttype = 'CBRE'
            THEN 'SALES_RETURN'
          WHEN a.billingdocumenttype = 'F2'
               AND a.salesorganization IN ('1001','2001','3001')
            THEN 'Supply'
          WHEN a.billingdocumenttype = 'F2'
               AND a.salesorganization IN ('1002','2002','3002')
            THEN 'Export'
          WHEN a.billingdocumenttype = 'JSN'
            THEN 'JOB_WORK'
          ELSE '' END  AS subsupplytype,
          b.customer as BilltoPartyCode,
          b.billlglname as BillToPartyLglName,
          b.billtrdname as Billtopartytrdname,
          b.address1 as billadd1,
          b.location as billLoc,
          CASE
          WHEN a.BillingDocumentType = 'F2' and ( a.SalesOrganization = '1002' or a.SalesOrganization = '2002' or a.SalesOrganization = '3002' )
          THEN '999999'
          WHEN a.BillingDocumentType = 'F2' and ( a.SalesOrganization = '1001' or a.SalesOrganization = '2001' or a.SalesOrganization = '3001' )
          AND  A.customerpricegroup = '12' OR A.customerpricegroup = '18'
          THEN '999999'
          ELSE
          b.pin END as billpin,
          CASE
          WHEN a.BillingDocumentType = 'F2' and ( a.SalesOrganization = '1002' or a.SalesOrganization = '2002' or a.SalesOrganization = '3002' )
          THEN '96'
          WHEN a.BillingDocumentType = 'F2' and ( a.SalesOrganization = '1001' or a.SalesOrganization = '2001' or a.SalesOrganization = '3001' )
          AND  A.customerpricegroup = '12' OR A.customerpricegroup = '18'
          THEN '96'
          ELSE
          b.statecode END as billstcd,
          b.regionname as BillRegionname,
          CASE
          when a.FreeDefinedAttribute01 = '01'
          then 'URP'
          WHEN a.BillingDocumentType = 'F2' and ( a.SalesOrganization = '1002' or a.SalesOrganization = '2002' or a.SalesOrganization = '3002' )
          THEN 'URP'
          ELSE
          b.Gstin END as BillGstin,
          b.country as Billcountry,
          gstidpass.gstno as SellerGstin,
          c.address1 as SellerAdress1,
          c.address3 as SellerAddress2,
          gstidpass.location as SellerLocation,
          gstidpass.pincode as SellerPin,
          gstidpass.statecode as SellerStcd, -- Note Assignment Plant Wise GST and Location
          d.legalname as SellerLeagalname,
          d.tradename as SellerTradeName,
          exp.billlglname as ExportLegalName,
          exp.address1 as ExportAdd1,
          exp.location as Exportlocation,
          exp.pin as ExportPin,
          exp.statecode as Exportstcd,
          exp.country as ExportCountry,
          c.address2 as Dispatchname,
          c.address1 as DispatchAddr1,
          c.address3 as DispatchAddr2,
          c.city as dispatchLoc,
          gstidpass.pincode as  dispatchPin,
          gstidpass.statecode as dispatchstcd,
          a.salesorganization,
          a.billingdocumentdate,
          a.yy1_truck_no_dlh,
          a.billingdocumenttype,
          a.YY1_PGI_STATUS_BDH,
          A.ShippingPoint,
          a.plant,
          B.Customer as cust,
          exp.customer as expcust,
          d.businessplace,
          a.yy1_shipping_poin_dlh,
          a.Division,
          A.yy1_lr_no_dlh,
          a.YY1_LR_DATE_DLH,
          a.accountingexchangerate,
          a.pincode,
          a.customerpricegroup,
          exp.customer
          from ZEWAYBILL_DOCS as a
          inner join ZEWAY_Partydetails( p_function => 'RE' ) as b on ( b.billingdocument = a.billingdocument and b.customer = a.soldtoparty and b.clnt = a.clnt )
          inner join zdb_plantadd_tmg as c on ( c.plant = a.plant and c.client = a.clnt )
          left outer join ZBUSINESSPLACE as d on ( d.billingdocument = a.billingdocument  )
          left outer join ZEWAY_Partydetails( p_function => 'WE' ) as  exp on ( exp.billingdocument = a.billingdocument and exp.clnt = a.clnt  )
          left outer join ZDISPATCH_DETAILS as dispathcdt on ( dispathcdt.billingdocument = a.billingdocument )
          inner join zirn_gst_id_pass as gstidpass on ( gstidpass.companycode = a.companycode and gstidpass.plant = a.plant and gstidpass.logicalsystem = :lv_sysid )
          wHERE a.clnt = SESSION_CONTEXT('CLIENT') ;


it_header = select DISTINCT  -- Header data and Item data combine
          a.client,
          a.DocumentNumber,
          a.DocumentType,
          a.DocumentDate,
          a.billingdocumentdate,
          a.salesorganization,
          a.SupplyType,
          a.SubSupplyType,
          a.BilltoPartyCode,
          a.BillToPartyLglName,
          a.Billtopartytrdname,
          a.billadd1,
          a.billLoc,
          a.billpin,
          a.billstcd,
          a.BillRegionname,
          a.BillGstin,
          a.Billcountry,
          a.SellerGstin,
          a.SellerAdress1,
          a.SellerAddress2,
          a.SellerLocation,
          a.SellerPin,
          a.SellerStcd,
          a.SellerLeagalname,
          a.SellerTradeName,
          a.ExportLegalName,
          a.ExportAdd1,
          a.Exportlocation,
          a.ExportPin,
          a.Exportstcd,
          a.ExportCountry,
          case when a.businessplace <> a.yy1_shipping_poin_dlh and a.dispatchpin <> dispathcdt.Dispatch_pincode
          then  dispathcdt.Dispatchname
          else
          a.Dispatchname end as Dispatchname,
          case  when a.businessplace <> a.yy1_shipping_poin_dlh and a.dispatchpin <> dispathcdt.Dispatch_pincode
          then  dispathcdt.Dispatchaddress
          else
          a.DispatchAddr1 end as DispatchAddr1 ,
          case when a.businessplace <> a.yy1_shipping_poin_dlh and a.dispatchpin <> dispathcdt.Dispatch_pincode
          then  dispathcdt.Dispatchaddress
          else
          a.DispatchAddr2 end as DispatchAddr2,
          case  when a.businessplace <> a.yy1_shipping_poin_dlh and a.dispatchpin <> dispathcdt.Dispatch_pincode
          then  dispathcdt.Dispatch_city
          else
          a.dispatchLoc end as dispatchLoc,
          case  when a.businessplace <> a.yy1_shipping_poin_dlh and a.dispatchpin <> dispathcdt.Dispatch_pincode
          then  dispathcdt.Dispatch_pincode
          else
          a.dispatchPin end dispatchPin ,
          case  when a.businessplace <> a.yy1_shipping_poin_dlh and a.dispatchpin <> dispathcdt.Dispatch_pincode
          then  dispathcdt.Dispatch_stcd
          else
          a.dispatchstcd end as dispatchstcd,
          b.billingdocumentitem as Items,
          b.prodname,
          case when ( a.Division = '10' or a.Division = '11' )
          then matdes.customermaterialdec
          else
          b.proddesc end as proddesc,
          b.hsncode,
          b.qty,
          b.unit,
          case
          when a.YY1_PGI_STATUS_BDh = '02' and ( a.SalesOrganization = '1002' or a.SalesOrganization = '2002' or a.SalesOrganization = '3002' )
          then NULLIF( basicval.conditionratevalue , 0) / NULLIF( basicval.conditionquantity , 0 ) * coalesce( B.QTY , 0 )
          else
          coalesce(c.conditionamount, 0) + coalesce( zroy.conditionamount , 0 ) + coalesce( ZDMF.conditionamount , 0 ) + coalesce( ZNME.conditionamount , 0 ) end  as AssAmt,
          cgst.conditionrateratio as CgstRt,
          cgst.conditionamount as CgstAmt,
          sgst.conditionrateratio as sgstRt,
          sgst.conditionamount as sgstamt,
          case
          when a.YY1_PGI_STATUS_BDh = '02' and ( a.SalesOrganization = '1002' or a.SalesOrganization = '2002' or a.SalesOrganization = '3002' )
          then joigval.conditionratevalue
          else
          igst.conditionrateratio end as igstrt,
          case
          when a.YY1_PGI_STATUS_BDh = '02' and ( a.SalesOrganization = '1002' or a.SalesOrganization = '2002' or a.SalesOrganization = '3002' )
          then NULLIF( basicval.conditionratevalue , 0) / NULLIF( basicval.conditionquantity , 0 ) * coalesce( B.QTY , 0 ) * coalesce(joigval.conditionratevalue , 0 ) / 100
          else
          igst.conditionamount end as igstamt,
          othchrg.conditionamount as OthChrg,

-- Total Value PARTITION  By Document Number Item

          SUM(case
          when a.YY1_PGI_STATUS_BDh = '02' and ( a.SalesOrganization = '1002' or a.SalesOrganization = '2002' or a.SalesOrganization = '3002' )
          then NULLIF( basicval.conditionratevalue , 0) / NULLIF( basicval.conditionquantity , 0 ) * coalesce( B.QTY , 0 )
          else
          coalesce(c.conditionamount, 0) + coalesce( zroy.conditionamount , 0 ) + coalesce( ZDMF.conditionamount , 0 ) + coalesce( ZNME.conditionamount , 0 ) end ) OVER (PARTITION BY  A.documentnumber ) as TotalAssessableAmount,
           totcgst.conditionamount   as TotalCgstAmount, -- Fetch from Header
           totsgst.conditionamount AS TotalSgstAmount, -- Fetch from Header
           sum(case
          when a.YY1_PGI_STATUS_BDh = '02' and ( a.SalesOrganization = '1002' or a.SalesOrganization = '2002' or a.SalesOrganization = '3002' )
          then  NULLIF( basicval.conditionratevalue , 0) / NULLIF( basicval.conditionquantity , 0 ) * coalesce( B.QTY , 0 ) * coalesce(joigval.conditionratevalue , 0 ) / 100
          else
          igst.conditionamount end ) OVER (PARTITION BY bill.billingdocument ) as TotalIgstAmount,
           totothamt.conditionamount    as OtherAmount,
          tottcsamt.conditionamount as OtherTcsAmount,
          case
          when a.billingdocumenttype = 'F8'
          then
          sum(case
          when a.YY1_PGI_STATUS_BDh = '02' and ( a.SalesOrganization = '1002' or a.SalesOrganization = '2002' or a.SalesOrganization = '3002' )
          then NULLIF( basicval.conditionratevalue , 0) / NULLIF( basicval.conditionquantity , 0 ) * coalesce( B.QTY , 0 ) +
           NULLIF( basicval.conditionratevalue , 0) / NULLIF( basicval.conditionquantity , 0 ) * coalesce( B.QTY , 0 ) * coalesce(joigval.conditionratevalue , 0 ) / 100
          else
          + coalesce( c.conditionamount , 0 ) + coalesce( zroy.conditionamount , 0 ) + coalesce( ZDMF.conditionamount , 0 ) + coalesce( ZNME.conditionamount , 0 )
          + coalesce( tottcsamt.conditionamount , 0 )
          end ) OVER (PARTITION BY  A.documentnumber )
          else -- elSE
          sum(case
          when a.YY1_PGI_STATUS_BDh = '02' and ( a.SalesOrganization = '1002' or a.SalesOrganization = '2002' or a.SalesOrganization = '3002' )
          then NULLIF( basicval.conditionratevalue , 0) / NULLIF( basicval.conditionquantity , 0 ) * coalesce( B.QTY , 0 ) +
           NULLIF( basicval.conditionratevalue , 0) / NULLIF( basicval.conditionquantity , 0 ) * coalesce( B.QTY , 0 ) * coalesce(joigval.conditionratevalue , 0 ) / 100
          else
          coalesce( cgst.conditionamount , 0 ) + coalesce( sgst.conditionamount , 0 ) + coalesce( igst.conditionamount , 0 )
          + coalesce( c.conditionamount , 0 ) + coalesce( zroy.conditionamount , 0 ) + coalesce( ZDMF.conditionamount , 0 ) + coalesce( ZNME.conditionamount , 0 )
          + coalesce( tottcsamt.conditionamount , 0 )
          end ) OVER (PARTITION BY  A.documentnumber ) end as  totalinvoicevalue , -- Total invoice Value amount
         CASE
          when :lv_sysid = 'ALZ' OR  :lv_sysid = 'B1H'
          then
          '03CTKPK4308J1ZQ' ELSE transp.Trasnporterid END as trasnportercode,
          case
          when deltrns.transportname != ''
          then deltrns.transportname
          else
          transp.transportername end as Transportername,
          a.yy1_truck_no_dlh as VehicleNumber,
          'ROAD' as TransMode,
          a.billingdocumenttype,
          eway.ebillno,
          eway.status,
          EWAY.distance,
          A.yy1_lr_no_dlh,
          a.YY1_LR_DATE_DLH,
          a.accountingexchangerate,
          a.pincode,
          a.customerpricegroup,
          a.customer
          from :ittab as a
          inner join zeway_itemlist as b on ( b.billingdocument = a.DocumentNumber )
          left outer join ZEWAYSUMCONITEMS( p_cndtype => 'ZASS' ) as c on ( c.billingdocument = b.billingdocument and c.billingdocumentitem = b.billingdocumentitem and c.clnt = a.client )
          left outer join ZEWAYSUMCONITEMS( p_cndtype => 'JOCG' ) as cgst on ( cgst.billingdocument = b.billingdocument and cgst.billingdocumentitem = b.billingdocumentitem and cgst.clnt = a.client)
          left outer join ZEWAYSUMCONITEMS( p_cndtype => 'JOSG' ) as sgst on ( sgst.billingdocument = b.billingdocument and sgst.billingdocumentitem = b.billingdocumentitem and sgst.clnt = a.client )
          left outer join ZEWAYSUMCONITEMS( p_cndtype => 'JOIG' ) as igst on ( igst.billingdocument = b.billingdocument and igst.billingdocumentitem = b.billingdocumentitem and igst.clnt = a.client )
          left outer join ZEWAYSUMCONITEMS( p_cndtype => 'ZJOW' ) as othchrg on ( othchrg.billingdocument = b.billingdocument and othchrg.billingdocumentitem = b.billingdocumentitem and othchrg.clnt = a.client )
          LEFT outer join zeway_prcghed(  p_cndtype => 'ZASS' ) as totassamt on ( totassamt.billingdocument = a.DocumentNumber and totassamt.clnt = a.client )
          LEFT outer join zeway_prcghed(  p_cndtype => 'JOCG' ) as totcgst on ( totcgst.billingdocument = a.DocumentNumber  and totcgst.clnt = a.client )
          LEFT outer join zeway_prcghed(  p_cndtype => 'JOSG' ) as totsgst on ( totsgst.billingdocument = a.DocumentNumber  and  totsgst.clnt = a.client )
          LEFT outer join zeway_prcghed(  p_cndtype => 'JOIG' ) as totigst on ( totigst.billingdocument = a.DocumentNumber  and  totigst.clnt = a.client )
          LEFT outer join zeway_prcghed(  p_cndtype => 'ZJOW' ) as totothamt on ( totothamt.billingdocument = a.DocumentNumber    and totothamt.clnt = a.client )
          LEFT outer join zeway_prcghed(  p_cndtype => 'JTC2' ) as tottcsamt on ( tottcsamt.billingdocument = a.DocumentNumber and tottcsamt.clnt = a.client )
          LEFT outer join ZEWAYSUMCONITEMS( p_cndtype => 'ZROY' ) as zroy on ( zroy.billingdocument = a.DocumentNumber and zroy.billingdocumentitem = b.billingdocumentitem  and zroy.clnt = a.client )
          LEFT OUTER JOIN ZEWAYSUMCONITEMS( p_cndtype => 'ZDMF' ) as ZDMF on ( ZDMF.billingdocument = a.DocumentNumber and zdmf.billingdocumentitem = b.billingdocumentitem and  ZDMF.clnt = a.client )
          LEFT OUTER JOIN ZEWAYSUMCONITEMS( p_cndtype => 'ZNME' ) as ZNME on ( ZNME.billingdocument = a.DocumentNumber and znme.clnt = a.client and znme.billingdocumentitem = b.billingdocumentitem )
          LEFT OUTER JOIN zexp_transname( P_pf => 'Z5' ) as transp on ( transp.billingdocument = b.billingdocument  )
          leFT outer join ZDEL_TRANSPNAME as deltrns on ( deltrns.BillingDocument = b.billingdocument )
          LEFT Outer JOIN Zexp_Conewaybil as basicval on ( basicval.billingdocument = a.DocumentNumber and basicval.billingdocumentitem = b.BillingDocumentItem and basicval.conditiontype = 'ZPR1' )
          LEFT Outer JOIN Zexp_Conewaybil as joigval on ( joigval.billingdocument = a.DocumentNumber and joigval.billingdocumentitem = b.BillingDocumentItem and joigval.conditiontype = 'JOIG' )
          LEFT OUTER JOIN zeway_table as eway on ( eway.docno = a.DocumentNumber )
          left outer join ZDISPATCH_DETAILS as dispathcdt on ( dispathcdt.billingdocument = a.DocumentNumber )
          leFT outer join zmat_destmg as matdes on (  matdes.material = b.prodname )
          LEFT OUTER JOIN zbil_docheadeway as bill on ( bill.billingdocument = a.documentnumber )
          where a.client = SESSION_CONTEXT('CLIENT')   ;

it_final1 = select DISTINCT
          a.client,
          a.DocumentNumber,
          a.DocumentType,
          a.DocumentDate,
          a.billingdocumentdate,
          a.salesorganization,
          a.SupplyType,
          a.SubSupplyType,
          a.BilltoPartyCode,
          a.BillToPartyLglName,
          a.Billtopartytrdname,
          a.billadd1,
          a.billLoc,
          a.billpin,
          a.billstcd,
          a.BillRegionname,
          a.BillGstin,
          a.Billcountry,
          a.SellerGstin,
          a.SellerAdress1,
          a.SellerAddress2,
          a.SellerLocation,
          a.SellerPin,
          a.SellerStcd,
          a.SellerLeagalname,
          a.SellerTradeName,
          a.ExportLegalName,
          a.ExportAdd1,
          a.Exportlocation,
          a.ExportPin,
          a.Exportstcd,
          a.ExportCountry,
          case
          when b.billingdocument != ''
          then b.Dispatchname
          when c.billingdocument != ''
          then c.Dispatchname
          else
          a.Dispatchname end as Dispatchname,
          case
          when b.billingdocument != ''
          then b.Dispatchaddress
          when c.billingdocument != ''
          then c.Dispatchaddress
          else
          a.DispatchAddr1 end as DispatchAddr1,
          case
          when b.billingdocument != ''
          then b.YY1_shipping_poin_DLH
          when c.billingdocument != ''
          then c.YY1_shipping_poin_DLH
          else
          a.DispatchAddr2 end as DispatchAddr2,
          case
          when b.billingdocument != ''
          then b.Dispatch_city
          when c.billingdocument != ''
          then c.Dispatch_city
          else
          a.dispatchLoc end as dispatchLoc,
          case
          when b.billingdocument != ''
          then b.Dispatch_pincode
          when c.billingdocument != ''
          then c.Dispatch_pincode
          else
          a.dispatchPin end as dispatchPin,
          case
          when b.billingdocument != ''
          then b.Dispatch_stcd
          when c.billingdocument != ''
          then c.Dispatch_stcd
          else
          a.dispatchstcd end as dispatchstcd,
          a.Items,
          a.ProdName,
          a.proddesc,
          a.Hsncode,
          a.qty,
          a.unit,
          A.AssAmt as AssAmt,
          case a.billingdocumenttype
          when 'F8'
          then null
          else
          a.CgstRt end as CgstRt,
          case a.billingdocumenttype
          when 'F8'
          then null
         else a.CgstAmt end as CgstAmt,
         case a.billingdocumenttype
         when 'F8'
         then null
         else a.sgstRt end as sgstRt,
         case a.billingdocumenttype
         when 'F8'
         then null
          else a.sgstamt end as sgstamt,
          case a.billingdocumenttype
         when 'F8'
         then null
         else a.igstRt end as igstRt,
         case a.billingdocumenttype
         when 'F8'
         then null
         else a.igstamt end as igstamt,
          a.OthChrg as OthChrg,
           a.TotalAssessableAmount  as TotalAssessableAmount ,
           case a.billingdocumenttype
         when 'F8'
         then null
         else a.TotalCgstAmount end as TotalCgstAmount,
         case a.billingdocumenttype
         when 'F8'
         then null
         else   a.TotalSgstAmount end as TotalSgstAmount,
         case a.billingdocumenttype
         when 'F8'
         then null
         else  a.TotalIgstAmount end as TotalIgstAmount,
          a.OtherAmount as OtherAmount,
          a.OtherTcsAmount,
          a.TotalInvoiceValue AS  TotalInvoiceValue,
          a.Trasnportercode,
          a.Transportername,
          a.VehicleNumber,
          a.TransMode,
          a.billingdocumenttype,
          a.ebillno,
          a.status,
          a.distance,
          a.yy1_lr_no_dlh,
          a.YY1_LR_DATE_DLH,
          a.accountingexchangerate,
          a.pincode,
          a.customerpricegroup,
          a.customer
          from :it_header  as a
          left outer join zeway_disp_customer as b on ( b.billingdocument = a.DocumentNumber )
          left outer join zeway_disp_supplier as c on ( c.billingdocument = a.DocumentNumber )
           where a.client = SESSION_CONTEXT('CLIENT')   ;

it_final2 = select DISTINCT  -- Final data
          a.client,
          a.DocumentNumber,
          a.DocumentType,
          a.DocumentDate,
          a.billingdocumentdate,
          a.salesorganization,
          a.SupplyType,
          a.SubSupplyType,
          CAST( CASE
    WHEN a.BillingDocumentType = 'JSN' THEN 'Regular'
    WHEN a.SalesOrganization IN ('1002', '2002', '3002')
     and a.dispatchPin = a.SellerPin
        THEN 'Regular'
    WHEN a.dispatchPin <> a.SellerPin
         AND a.SalesOrganization IN ('1002', '2002', '3002') THEN 'Bill From' ---dispatch from
   WHEN A.customerpricegroup = '12' OR A.customerpricegroup = '18'
     and a.dispatchPin = a.SellerPin
    AND a.SalesOrganization IN ('1001', '2001', '3001')
    THEN 'Bill to-ship to'
     WHEN A.customerpricegroup = '12' OR A.customerpricegroup = '18'
      and a.dispatchPin <> a.SellerPin
    AND a.SalesOrganization IN ('1001', '2001', '3001') THEN 'Combination'
    WHEN    a.dispatchPin = a.SellerPin
         AND a.BilltoPartyCode <> a.Customer
         AND  A.customerpricegroup <> '12' AND A.customerpricegroup <> '18'
         AND a.SalesOrganization IN ('1001', '2001', '3001') THEN 'Bill to-ship to'
    WHEN a.dispatchPin <> a.SellerPin
         AND a.BilltoPartyCode = a.Customer
        AND  A.customerpricegroup <> '12' AND A.customerpricegroup <> '18'
         AND a.SalesOrganization IN ('1001', '2001', '3001') THEN 'Bill From' ---dispatch from
    WHEN a.dispatchPin = a.SellerPin   AND  A.customerpricegroup <> '12' AND A.customerpricegroup <> '18'
         AND a.BilltoPartyCode = a.Customer THEN 'Regular'
    ELSE 'Combination'
  END AS NVARCHAR(100)
) AS TransactionType,
          a.BilltoPartyCode,
          a.BillToPartyLglName,
          a.Billtopartytrdname,
          a.billadd1,
          a.billLoc,
          a.billpin,
          a.billstcd,
          a.BillRegionname,
          a.BillGstin,
          a.Billcountry,
          a.SellerGstin,
          a.SellerAdress1,
          a.SellerAddress2,
          a.SellerLocation,
          a.SellerPin,
          a.SellerStcd,
          a.SellerLeagalname,
          a.SellerTradeName,
          a.ExportLegalName,
          a.ExportAdd1,
          a.Exportlocation,
          a.ExportPin,
          a.Exportstcd,
          a.ExportCountry,
          a.Dispatchname,
          a.DispatchAddr1,
          a.DispatchAddr2,
          a.dispatchLoc,
          a.dispatchPin,
          a.dispatchstcd,
          a.Items,
          a.ProdName,
          a.proddesc,
          a.Hsncode,
          a.qty,
          a.unit,
          A.AssAmt,
          a.CgstRt,
          a.CgstAmt,
          a.sgstRt,
          a.sgstamt,
          a.igstRt,
          a.igstamt,
          a.OthChrg,
          a.TotalAssessableAmount,
          a.TotalCgstAmount,
          a.TotalSgstAmount,
          a.TotalIgstAmount,
          a.OtherAmount,
          a.OtherTcsAmount,
          a.TotalInvoiceValue,
          a.Trasnportercode,
          a.Transportername,
          a.VehicleNumber,
          a.TransMode,
          a.billingdocumenttype,
          a.ebillno,
          a.status,
          a.distance,
          a.yy1_lr_no_dlh,
          a.YY1_LR_DATE_DLH,
          a.accountingexchangerate
          from :it_final1  as a
           where a.client = SESSION_CONTEXT('CLIENT')   ;

 return :it_final2;
  ENDMETHOD.
ENDCLASS.
