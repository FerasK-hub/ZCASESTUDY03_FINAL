extend view entity ZC_CS03R_CUSTOMERS with
{
  @Consumption.valueHelpDefinition: [{
  entity: {
  name: 'ZCS03VH_VIP',
  element: 'Vip'
  },
  useForValidation: true
  }]
  ZCS03R_CUSTOMERS.ZZVip as ZZVip
}
