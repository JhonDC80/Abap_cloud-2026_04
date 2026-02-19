@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZDTJD_STUDENT'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_DTJD_STUDENT
  as select from ZDT_JD_STUDENT
{
  key student_id as StudentID,
  first_name as FirstName,
  last_name as LastName,
  course as Course,
  email as Email,
  @Semantics.user.createdBy: true
  local_create_by as LocalCreateBy,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  local_create_at as LocalCreateAt,
  @Semantics.user.localInstanceLastChangedBy: true
  local_last_changed_by as LocalLastChangedBy,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  local_last_changed_at as LocalLastChangedAt,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  last_changed_at as LastChangedAt
}
