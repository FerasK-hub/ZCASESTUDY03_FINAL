@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@Endusertext: {
  Label: '###GENERATED Core Data Service Entity'
}
@Objectmodel: {
  Sapobjectnodetype.Name: 'ZCS03_IMPORTLOG'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_CS03_IMPORTLOG
  provider contract TRANSACTIONAL_QUERY
  as projection on ZR_CS03_IMPORTLOG
  association [1..1] to ZR_CS03_IMPORTLOG as _BaseEntity on $projection.RUNUUID = _BaseEntity.RUNUUID and $projection.ENTRYNO = _BaseEntity.ENTRYNO
{
  key RunUUID,
  key EntryNo,
  SourceRow,
  Severity,
  FieldName,
  Company,
  ErrorText,
  RawLine,
  CreatedAt,
  CreatedBy,
  SourceTable,
  Status,
  @Semantics: {
    User.Createdby: true
  }
  RapCreatedBy,
  @Semantics: {
    Systemdatetime.Createdat: true
  }
  RapCreatedAt,
  @Semantics: {
    User.Localinstancelastchangedby: true
  }
  LocalLastChangedBy,
  @Semantics: {
    Systemdatetime.Localinstancelastchangedat: true
  }
  LocalLastChangedAt,
  @Semantics: {
    Systemdatetime.Lastchangedat: true
  }
  LastChangedAt,
  _BaseEntity
}
