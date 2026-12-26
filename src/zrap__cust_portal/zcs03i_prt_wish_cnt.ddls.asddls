@EndUserText.label: 'Artikelanzahl eigene Merkliste Team 03'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.ignorePropagatedAnnotations: true
define view entity ZCS03I_PRT_WISH_CNT
  as select from zcs03_prt_wish as Wish
    inner join zcs03_prt_ident as PortalUser
      on PortalUser.customerid = Wish.customerid
    inner join zcs03_portal_usr as Account
      on Account.customerid = Wish.customerid
{
  key Wish.customerid as Customerid,
      count( * )      as ItemCount
}
where PortalUser.sap_user = $session.user
  and Account.active = 'X'
group by Wish.customerid
