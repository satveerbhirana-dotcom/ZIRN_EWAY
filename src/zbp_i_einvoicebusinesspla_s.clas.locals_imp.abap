CLASS LHC_RAP_TDAT_CTS DEFINITION FINAL.
  PUBLIC SECTION.
    CLASS-METHODS:
      GET
        RETURNING
          VALUE(RESULT) TYPE REF TO IF_MBC_CP_RAP_Table_CTS.

ENDCLASS.

CLASS LHC_RAP_TDAT_CTS IMPLEMENTATION.
  METHOD GET.
    result = mbc_cp_api=>rap_table_cts( table_entity_relations = VALUE #(
                                         ( entity = 'EinvoiceBusinessPla' table = 'ZEINV_BUSPLACE' )
                                       ) ) ##NO_TEXT.
  ENDMETHOD.
ENDCLASS.
CLASS LHC_ZI_EINVOICEBUSINESSPLA_S DEFINITION FINAL INHERITING FROM CL_ABAP_BEHAVIOR_HANDLER.
  PRIVATE SECTION.
    METHODS:
      GET_INSTANCE_FEATURES FOR INSTANCE FEATURES
        IMPORTING
          KEYS REQUEST requested_features FOR EinvoiceBusinessAll
        RESULT result,
      selectcustomizingtransptreq FOR MODIFY
        IMPORTING
          KEYS FOR ACTION EinvoiceBusinessAll~SelectCustomizingTransptReq
        RESULT result,
      GET_GLOBAL_AUTHORIZATIONS FOR GLOBAL AUTHORIZATION
        IMPORTING
           REQUEST requested_authorizations FOR EinvoiceBusinessAll
        RESULT result.

ENDCLASS.

CLASS LHC_ZI_EINVOICEBUSINESSPLA_S IMPLEMENTATION.
  METHOD GET_INSTANCE_FEATURES.
    DATA: selecttransport_flag TYPE abp_behv_flag    VALUE if_abap_behv=>fc-o-enabled,
          edit_flag            TYPE abp_behv_flag    VALUE if_abap_behv=>fc-o-enabled.


    IF cl_bcfg_cd_reuse_api_factory=>get_cust_obj_service_instance(
     iv_objectname = 'ZEINV_BUSPLACE'
        iv_objecttype = cl_bcfg_cd_reuse_api_factory=>simple_table )->is_editable( ) = abap_false.
      edit_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
     DATA(transport_service) = cl_bcfg_cd_reuse_api_factory=>get_transport_service_instance(
                                iv_objectname = 'ZEINV_BUSPLACE'
                                iv_objecttype = cl_bcfg_cd_reuse_api_factory=>simple_table ).
    IF transport_service->is_transport_allowed( ) = abap_false.
      selecttransport_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
        READ ENTITIES OF ZI_EinvoiceBusinessPla_S  IN LOCAL MODE
    ENTITY EinvoiceBusinessAll
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(all).
    IF all[ 1 ]-%is_draft = if_abap_behv=>mk-off.
      selecttransport_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    result = VALUE #( (
               %TKY = all[ 1 ]-%tky
               %action-edit = edit_flag
               %assoc-_EinvoiceBusinessPla = edit_flag
               %action-SelectCustomizingTransptReq = selecttransport_flag ) ).
  ENDMETHOD.


  METHOD selectcustomizingtransptreq.
    MODIFY ENTITIES OF ZI_EinvoiceBusinessPla_S IN LOCAL MODE
      ENTITY EinvoiceBusinessAll
        UPDATE FIELDS ( TransportRequestID )
        WITH VALUE #( FOR key IN keys
                        ( %TKY               = key-%TKY
                          TransportRequestID = key-%param-transportrequestid
                         ) ).

    READ ENTITIES OF ZI_EinvoiceBusinessPla_S IN LOCAL MODE
      ENTITY EinvoiceBusinessAll
        ALL FIELDS WITH CORRESPONDING #( keys )
        RESULT DATA(entities).
    result = VALUE #( FOR entity IN entities
                        ( %tky   = entity-%tky
                          %param = entity ) ).
  ENDMETHOD.
  METHOD get_global_authorizations.
    AUTHORITY-CHECK OBJECT 'S_TABU_NAM' ID 'TABLE' FIELD 'ZI_EINVOICEBUSINESSPLA' ID 'ACTVT' FIELD '02'.
    DATA(is_authorized) = COND #( WHEN sy-subrc = 0 THEN if_abap_behv=>auth-allowed
                                  ELSE if_abap_behv=>auth-unauthorized ).
    result-%UPDATE      = is_authorized.
    result-%ACTION-Edit = is_authorized.
    result-%ACTION-SelectCustomizingTransptReq = is_authorized.
  ENDMETHOD.
  ENDCLASS.

CLASS LSC_ZI_EINVOICEBUSINESSPLA_S DEFINITION FINAL INHERITING FROM CL_ABAP_BEHAVIOR_SAVER.
  PROTECTED SECTION.
    METHODS:
      save_modified REDEFINITION.
ENDCLASS.

CLASS LSC_ZI_EINVOICEBUSINESSPLA_s IMPLEMENTATION.
  METHOD SAVE_MODIFIED.
    DATA(transport_from_singleton) = VALUE #( update-einvoicebusinessall[ 1 ]-TransportRequestID OPTIONAL ).
    IF transport_from_singleton IS NOT INITIAL.
      lhc_rap_tdat_cts=>get( )->record_changes(
                                  transport_request = transport_from_singleton
                                  create            = REF #( create )
                                  update            = REF #( update )
                                  delete            = REF #( delete ) )->update_last_changed_date_time( view_entity_name   = 'ZI_ZEINVOICEBUSINESSPLA'
                                                                                                        maintenance_object = 'ZEINVOICEBUSINESSPLA' ).
    ENDIF.
  ENDMETHOD.
ENDCLASS.
CLASS LHC_ZI_EINVOICEBUSINESSPLA DEFINITION FINAL INHERITING FROM CL_ABAP_BEHAVIOR_HANDLER.
  PRIVATE SECTION.
    METHODS:
      validatetransportrequest FOR VALIDATE ON SAVE
        IMPORTING
           keys FOR EinvoiceBusinessAll~ValidateTransportRequest,
           get_global_features FOR GLOBAL FEATURES
           IMPORTING
           REQUEST requested_features FOR EinvoiceBusinessPla
        RESULT result.
ENDCLASS.

CLASS LHC_ZI_EINVOICEBUSINESSPLA IMPLEMENTATION.

  METHOD GET_GLOBAL_FEATURES.
    DATA edit_flag TYPE abp_behv_flag VALUE if_abap_behv=>fc-o-enabled.
    IF cl_bcfg_cd_reuse_api_factory=>get_cust_obj_service_instance(
         iv_objectname = 'ZUNIT_MEASURETMG'
         iv_objecttype = cl_bcfg_cd_reuse_api_factory=>simple_table )->is_editable( ) = abap_false.
      edit_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    result-%UPDATE = edit_flag.
    result-%DELETE = edit_flag.
  ENDMETHOD.


  METHOD validatetransportrequest.
    DATA change TYPE REQUEST FOR CHANGE ZI_EinvoiceBusinessPla_S.
     SELECT SINGLE transportrequestid
      FROM zunit_measu_d_s
      WHERE singletonid = 1
      INTO @DATA(transportrequestid).
lhc_rap_tdat_cts=>get( )->validate_changes(
  transport_request = transportrequestid
  table             = 'ZUNIT_MEASURETMG'
  keys              = REF #( keys )
  reported          = REF #( reported )
  failed            = REF #( failed )
  change            = REF #( change-einvoicebusinesspla ) ).

  ENDMETHOD.
ENDCLASS.
