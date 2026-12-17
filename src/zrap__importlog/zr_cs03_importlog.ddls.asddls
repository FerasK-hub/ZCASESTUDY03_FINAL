@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZCS03_IMPORTLOG'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_CS03_IMPORTLOG
  as select from ZCS03_IMPORTLOG
{
  key run_uuid as RunUUID,
  key entry_no as EntryNo,
  source_row as SourceRow,
  severity as Severity,
  field_name as FieldName,
  company as Company,
  error_text as ErrorText,
  raw_line as RawLine,
  created_at as CreatedAt,
  created_by as CreatedBy,
  source_table as SourceTable,
  status as Status,
  @Semantics.user.createdBy: true
  rap_created_by as RapCreatedBy,
  @Semantics.systemDateTime.createdAt: true
  rap_created_at as RapCreatedAt,
  @Semantics.user.localInstanceLastChangedBy: true
  local_last_changed_by as LocalLastChangedBy,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  local_last_changed_at as LocalLastChangedAt,
  @Semantics.systemDateTime.lastChangedAt: true
  last_changed_at as LastChangedAt
}
