enum GradeLevel {
  grade1('一年级'),
  grade2('二年级'),
  grade3('三年级'),
  grade4('四年级'),
  grade5('五年级'),
  grade6('六年级'),
  unrestricted('不限');

  const GradeLevel(this.label);

  final String label;
}
