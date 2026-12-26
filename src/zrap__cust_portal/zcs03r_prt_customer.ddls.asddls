@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Meine Kundendaten'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.supportedCapabilities: [#UI_PROVIDER_PROJECTION_SOURCE]
define root view entity ZCS03R_PRT_CUSTOMER
  as select from    ZCS03R_CUSTOMERS    as Customer
    inner join      zcs03_prt_ident     as PortalUser on PortalUser.customerid = Customer.Customerid
    inner join      zcs03_portal_usr    as Account    on Account.customerid = PortalUser.customerid
    left outer join ZCS03I_PRT_WISH_CNT as WishCount  on WishCount.Customerid = PortalUser.customerid

  composition [0..*] of ZCS03R_PRT_ORDER as _Orders
  composition [0..*] of ZCS03R_PRT_WISH  as _Wishlist
{
      @EndUserText.label: 'Kundennummer'
  key Customer.Customerid                 as Customerid,

      @EndUserText.label: 'Firmenname'
      Customer.Company                    as Company,

      @EndUserText.label: 'Anrede'
      Customer.Salutation                 as Salutation,
      @EndUserText.label: 'Vorname'
      Customer.FirstName                  as FirstName,
      @EndUserText.label: 'Nachname'
      Customer.LastName                   as LastName,

      @EndUserText.label: 'Straße und Hausnummer'
      Customer.Street                     as Street,
      @EndUserText.label: 'Postleitzahl'
      Customer.Postcode                   as Postcode,
      @EndUserText.label: 'Ort'
      Customer.City                       as City,
      @EndUserText.label: 'Land'
      Customer.Country                    as Country,

      @EndUserText.label: 'Telefon'
      Customer.Phone                      as Phone,
      @EndUserText.label: 'E-Mail-Adresse'
      Customer.Email                      as Email,
      @EndUserText.label: 'Sprache'
      Customer.Language                   as Language,
      @EndUserText.label: 'Währung'
      Customer.Currency                   as Currency,

      @EndUserText.label: 'Abmelden'
      cast( 'Abmelden' as abap.char(20) ) as PortalLogoutText,

      @EndUserText.label: 'Portal-Abmeldung'
      cast( 'https://7cb06a6b-1093-4d2c-8f9a-971908223a64.abap-web.eu10.hana.ondemand.com/sap/bc/http/sap/ZS03_PORTAL?sap-client=100&logout=1'
            as abap.char(180) )           as PortalLogoutUrl,

      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      Customer.LocalLastChangedAt         as LocalLastChangedAt,
      
      @EndUserText.label: 'Artikel in Merkliste'
      coalesce( WishCount.ItemCount, abap.int4'0' ) as PortalWishlistCount,

      cast( case when WishCount.ItemCount > 0 then 3
                 else 0 end as abap.int1 ) as PortalWishlistCriticality,
                 

      _Orders,
      _Wishlist
}
where
      PortalUser.sap_user = $session.user
  and Account.active      = 'X'
