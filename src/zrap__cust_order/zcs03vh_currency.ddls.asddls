@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Währungsauswahl'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.resultSet.sizeCategory: #XS
define view entity ZCS03VH_CURRENCY
  as select from    I_Currency     as C
    left outer join I_CurrencyText as T on  T.Currency = C.Currency
                                        and T.Language = $session.system_language
{
      @EndUserText.label: 'Währung'
      @ObjectModel.text.element: ['CurrencyName']
      @UI.textArrangement: #TEXT_LAST
  key C.Currency     as Currency,

      @EndUserText.label: 'Währungsbezeichnung'
      @Semantics.text: true
      T.CurrencyName as CurrencyName
}
where
     C.Currency = 'EUR'
  or C.Currency = 'USD'
  or C.Currency = 'GBP'
  or C.Currency = 'CHF'
  or C.Currency = 'JPY'
