@EndUserText.label: 'Portal-Passwort setzen'
define abstract entity ZA_CS03_PORTAL_PW
{
  @EndUserText.label: 'Neues Passwort'
  @UI.masked: true
  NewPassword     : abap.sstring(128);

  @EndUserText.label: 'Passwort wiederholen'
  @UI.masked: true
  ConfirmPassword : abap.sstring(128);
}
