//@EndUserText.label: 'Student - Interface'
//@AccessControl.authorizationCheck: #NOT_REQUIRED
//@Metadata.ignorePropagatedAnnotations: true
//@Metadata.allowExtensions: true
//define view entity ZI_STUDENT_2
//  as select from zdt_jd_student
//{
//
//  key student_id            as StudentID,
//      first_name            as FirstName,
//      last_name             as LastName,
//      course                as Course,
//      email                 as Email,
//
//      local_create_by       as LocalCreateBy,
//      local_create_at       as LocalCreateAt,
//      local_last_changed_by as LocalLastChangedBy,
//      local_last_changed_at as LocalLastChangedAt,
//      last_changed_at       as LastChangedAt
//}
//@EndUserText.label: 'Upload students from text'
//define abstract entity ZI_STUDENT_2
//{
//  DummyKey     : abap.string;
//  delimiter_1  : abap.char(1);
//}

@EndUserText.label: 'Upload Students - Params'
define abstract entity ZI_STUDENT_2
{
  key DummyKey    : abap.char(1);
      FileContent : abap.string;
      Delimiter   : abap.char(1);
}
