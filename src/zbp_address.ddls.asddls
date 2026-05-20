@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Business Partner Address'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZBP_ADDRESS  as select from I_BusinessPartner as a
inner join I_BusPartAddress as b on ( b.BusinessPartner = a.BusinessPartner ) 
inner join I_Address_2 as c on ( c.AddressID = b.AddressID ) 
inner join I_RegionText as d on (d.Region = c.Region and d.Language = 'E' and d.Country = c.Country )
inner join I_CountryText as e on ( e.Country = c.Country and e.Language = 'E' ) 
left outer join I_Businesspartnertaxnumber as f on ( f.BusinessPartner = a.BusinessPartner )
left outer join I_AddressEmailAddress_2 as g on ( g.AddressID = b.AddressID  and g.AddressPersonID = c.AddressPersonID )
left outer join I_AddressPhoneNumber_2 as h on ( h.AddressID = b.AddressID and h.AddressPersonID = c.AddressPersonID )
left outer join I_BpContactToAddress as i on ( i.AddressID = b.AddressID  )
left outer join I_BusinessPartner as j on (j.BusinessPartner = i.BusinessPartnerPerson )
left outer join I_BusPartAddress as k on ( k.BusinessPartner = j.BusinessPartner )
left outer join I_Address_2 as l on ( l.AddressID = k.AddressID )
left outer join I_AddressEmailAddress_2 as m on ( m.AddressID = l.AddressID  and m.AddressPersonID = l.AddressPersonID )
left outer join I_AddressPhoneNumber_2 as n on ( n.AddressID = l.AddressID and n.AddressPersonID = l.AddressPersonID )
{
  key a.BusinessPartner,
  key a.BusinessPartnerFullName,
  key b.AddressID ,
      concat_with_space ( concat_with_space( concat_with_space( a.OrganizationBPName1 , a.OrganizationBPName2 , 1 ) , a.OrganizationBPName3 , 1 ) , a.OrganizationBPName4 , 1 ) as OrganizationFullName ,
      c.StreetName as StreetNamemn,
      concat_with_space( c.StreetPrefixName1 , c.StreetPrefixName2 , 1 ) as StreetName ,
      concat_with_space( concat_with_space( c.StreetName , c.StreetPrefixName1 , 1 ) , c.StreetPrefixName2 , 1 ) as StreetNameFull ,
      c.CityName ,
      c.Region,
      c.PostalCode,
      c.Country,
      d.RegionName ,
      e.CountryName,
      f.BPTaxNumber as Gstin,
      substring( f.BPTaxNumber , 3 , 10 ) as pannumber ,
      g.EmailAddress as EmailAddress ,
      h.InternationalPhoneNumber  as PhoneNumber ,
      i.BusinessPartnerPerson  as ContactPerson, // Fields For Contact Person Now Start,
      j.BusinessPartnerFullName as ContactPersonFullName ,
      k.AddressID as ContactAddressid,
      l.CityName as ContactPersoncity ,
      l.Region as Contactpersonregion,
      l.Street as Contactpersonstreet,
      concat_with_space( l.StreetPrefixName1 , l.StreetPrefixName2 , 1 ) as contactpersonstreetfull ,
      m.EmailAddress as Contactpersonmail,
      case 
        when i.MobilePhoneNumber  is not initial 
         then i.MobilePhoneNumber
         when i.PhoneNumber is not initial 
          then i.PhoneNumber
           else n.InternationalPhoneNumber end as ContactPeronPhonenumber
      
}
