@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZDTJD_STUDENT'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_DTJD_STUDENT
  provider contract transactional_query
  as projection on ZR_DTJD_STUDENT
  association [1..1] to ZR_DTJD_STUDENT as _BaseEntity on $projection.StudentID = _BaseEntity.StudentID
{
  key StudentID,
  FirstName,
  LastName,
  Course,
  Email,
  @Semantics: {
    user.createdBy: true
  }
  LocalCreateBy,
  @Semantics: {
    systemDateTime.localInstanceLastChangedAt: true
  }
  LocalCreateAt,
  @Semantics: {
    user.localInstanceLastChangedBy: true
  }
  LocalLastChangedBy,
  @Semantics: {
    systemDateTime.localInstanceLastChangedAt: true
  }
  LocalLastChangedAt,
  @Semantics: {
    systemDateTime.localInstanceLastChangedAt: true
  }
  LastChangedAt,
  _BaseEntity
}







