@AbapCatalog.sqlViewName: 'ZI_STUDNET'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Student - Interface'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view ZCDS_JD_STUDENT
  as select from zdt_jd_student
{

  student_id            as StudentId,
  first_name            as FirstName,
  last_name             as LastName,
  course                as Course,
  email                 as Email,
  local_create_by       as LocalCreateBy,
  local_create_at       as LocalCreateAt,
  local_last_changed_by as LocalLastChangedBy,
  local_last_changed_at as LocalLastChangedAt,
  last_changed_at       as LastChangedAt

}
