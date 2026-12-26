@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: 'Kunden mit Kontakten und Bestellungen'
}
@ObjectModel: {
  supportedCapabilities: [ #UI_PROVIDER_PROJECTION_SOURCE ]
}
@AccessControl.authorizationCheck: #CHECK
define root view entity ZC_CS03R_CUSTOMERS
  provider contract transactional_query
  as projection on ZCS03R_CUSTOMERS

  association [1..1] to ZCS03R_CUSTOMERS as _BaseEntity on $projection.Customerid = _BaseEntity.Customerid

  association [0..*] to ZCS03I_INVOICE   as _Invoices   on $projection.Customerid = _Invoices.Customerid

{
          @EndUserText: {
            label: 'Kunde',
            quickInfo: 'Datenelement Kunde'
          }
  key     Customerid,
          @EndUserText: {
            label: 'SALUTATION',
            quickInfo: 'SALUTATION'
          }
          Salutation,
          @EndUserText: {
            label: 'Last Name',
            quickInfo: 'LAST_NAME'
          }
          LastName,
          @EndUserText: {
            label: 'FIRST NAME',
            quickInfo: 'First Name'
          }
          FirstName,
          @EndUserText: {
            label: 'COMPANY',
            quickInfo: 'COMPANY'
          }
          Company,
          @EndUserText: {
            label: 'STREET',
            quickInfo: 'STREET'
          }
          Street,
          @EndUserText: {
            label: 'CITY',
            quickInfo: 'CITY'
          }
          City,
          Country,
          @EndUserText: {
            label: 'Postal Code',
            quickInfo: 'Flight Reference Scenario: Postal Code'
          }
          @Consumption.valueHelpDefinition: [{
          entity: {
          name: 'ZCS03VH_POSTCODE',
          element: 'Postcode'
          },
          additionalBinding: [
          { localElement: 'Country', element: 'Country', usage: #RESULT },
          { localElement: 'City', element: 'City', usage: #RESULT }
          ],
          useForValidation: true
          }]
          Postcode,
          @EndUserText: {
            label: '',
            quickInfo: 'ACC_LOCK'
          }
          AccLock,
          @EndUserText: {
            label: 'LAST_DATE',
            quickInfo: 'LAST_DATE'
          }
          LastDate,
          @EndUserText: {
            label: 'SALES_VOLUME',
            quickInfo: 'SALES_VOLUME'
          }
          @Semantics: {
            amount.currencyCode: 'Currency'
          }
          SalesVolume,
          @EndUserText: {
            label: 'Total sale target',
            quickInfo: 'Total sale target'
          }
          @Semantics: {
            amount.currencyCode: 'CurrencyTarget'
          }
          SalesVolumeTarget,
          @EndUserText: {
            label: 'CHANGE_RATE_DATE',
            quickInfo: 'CHANGE_RATE_DATE'
          }
          ChangeRateDate,
          @EndUserText: {
            label: 'FAX',
            quickInfo: 'FAX'
          }
          Fax,
          @EndUserText: {
            label: 'PHONE Number',
            quickInfo: 'PHONE Number'
          }
          Phone,
          @EndUserText: {
            label: 'EMAIL Adress',
            quickInfo: 'EMAIL Adress'
          }
          Email,
          @EndUserText: {
            label: 'URL Adresse',
            quickInfo: 'URL Adresse'
          }
          Url,
          @EndUserText: {
            label: 'CURRENCY',
            quickInfo: 'CURRENCY'
          }
          @Consumption.valueHelpDefinition: [{
          entity: {
          name: 'ZCS03VH_CURRENCY',
          element: 'Currency'
          },
          useForValidation: true
          }]
          Currency,
          @EndUserText: {
            label: 'CURRENCY_TARGET',
            quickInfo: 'CURRENCY_TARGET'
          }
          @Consumption.valueHelpDefinition: [{
          entity: {
          name: 'ZCS03VH_CURRENCY',
          element: 'Currency'
          },
          useForValidation: true
          }]
          CurrencyTarget,
          @EndUserText: {
            label: 'LANGUAGE',
            quickInfo: 'LANGUAGE'
          }
          @Consumption.valueHelpDefinition: [{
          entity: {
          name: 'I_Language',
          element: 'LanguageISOCode'
          },
          useForValidation: true
          }]
          Language,
          @EndUserText: {
            label: 'Weblogin for Cust',
            quickInfo: 'Weblogin for Customer'
          }
          Weblogin,
          @EndUserText: {
            label: 'Webpassword',
            quickInfo: 'Webpassword'
          }
          Webpw,
          @EndUserText: {
            label: 'all information',
            quickInfo: 'All Information'
          }
          Memo,
          @EndUserText: {
            label: 'Angelegt von',
            quickInfo: 'Angelegt von Benutzer'
          }
          @Semantics: {
            user.createdBy: true
          }
          CreatedBy,
          @EndUserText: {
            label: 'Angelegt am',
            quickInfo: 'Anlegedatum/-uhrzeit'
          }
          @Semantics: {
            systemDateTime.createdAt: true
          }
          CreatedAt,
          @EndUserText: {
            label: 'Geändert von (lokal)',
            quickInfo: 'Letzte Änderung der lokalen Instanz durch Benutzer'
          }
          @Semantics: {
            user.localInstanceLastChangedBy: true
          }
          LocalLastChangedBy,
          @EndUserText: {
            label: 'Geändert am (lokal)',
            quickInfo: 'Datum und Uhrzeit der letzten Änderung der lokalen Instanz'
          }
          @Semantics: {
            systemDateTime.localInstanceLastChangedAt: true
          }
          LocalLastChangedAt,
          @EndUserText: {
            label: 'Geändert am',
            quickInfo: 'Datum und Uhrzeit der letzten Änderung'
          }
          @Semantics: {
            systemDateTime.lastChangedAt: true
          }
          LastChangedAt,

          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_CS03_ORDER_COUNT'
  virtual OrderCount         : abap.int4,

          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_CS03_CUSTOMER_LINKS'
  virtual ImportLogText      : abap.char(30),

          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_CS03_CUSTOMER_LINKS'
  virtual ImportLogUrl       : abap.char(1024),

          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_CS03_CUSTOMER_LINKS'
  virtual CustomizingText    : abap.char(30),

          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_CS03_CUSTOMER_LINKS'
  virtual CustomizingUrl     : abap.char(1024),

          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_CS03_CUSTOMER_LINKS'
  virtual WarehouseText      : abap.char(35),

          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_CS03_CUSTOMER_LINKS'
  virtual WarehouseUrl       : abap.char(1024),

          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_CS03_CUSTOMER_LINKS'
  virtual StatisticsText     : abap.char(30),

          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_CS03_CUSTOMER_LINKS'
  virtual StatisticsUrl      : abap.char(1024),

          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_CS03_ORDER_PDF_LINK'
  virtual OrderPdfText       : abap.char(40),

          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_CS03_ORDER_PDF_LINK'
  virtual OrderPdfUrl        : abap.char(512),

          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_CS03_ORDER_PDF_LINK'
  virtual OrderPdfHint       : abap.char(80),

          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_CS03_ORDER_PDF_LINK'
  virtual HideOrderPdfLink   : abap_boolean,

          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_CS03_ORDER_PDF_LINK'
  virtual HideOrderPdfHint   : abap_boolean,

          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_CS03_CUSTOMER_LINKS'
  virtual PortalText         : abap.char(30),

          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_CS03_CUSTOMER_LINKS'
  virtual PortalUrl          : abap.char(1024),

          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_CS03_CUSTOMER_LINKS'
  virtual InvoiceAppText     : abap.char(30),

          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_CS03_CUSTOMER_LINKS'
  virtual InvoiceAppUrl      : abap.char(1024),

          @EndUserText.label: 'Portal-Passwort'
          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_CS03_PORTAL_HINT'
  virtual PortalPasswordHint : abap.char(80),

          _Contacts  : redirected to composition child ZC_CS03R_CONTACTS,
          _Orders    : redirected to composition child ZC_CS03R_CUSTORDERS,
          _Documents : redirected to composition child ZC_CS03R_CUST_DOC,
          _BaseEntity,
          _Invoices
}
