@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Zusaetzliche Kundenkontakte'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.supportedCapabilities: [#UI_PROVIDER_PROJECTION_SOURCE]
define view entity ZCS03R_CONTACTS
  as select from zcs03_contacts

  association to parent ZCS03R_CUSTOMERS as _Customer
    on $projection.Customerid = _Customer.Customerid
    
      association [0..1] to ZCS03VH_CONTACTTYPE as _ContactTypeVH
    on $projection.ContactType = _ContactTypeVH.ContactType

{
  key customerid                  as Customerid,
  key contactid                   as Contactid,
      contact_type                as ContactType,
      contact_value               as ContactValue,
 
      _Customer,
      _ContactTypeVH
}
