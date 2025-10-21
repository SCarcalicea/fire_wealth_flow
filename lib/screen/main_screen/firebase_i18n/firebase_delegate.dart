import 'package:firebase_ui_localizations/firebase_ui_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class FlutterFireUIRoLocalizationsDelegate extends LocalizationsDelegate<FirebaseUILocalizations> {

  @override
  bool isSupported(Locale locale) {
    return locale.languageCode == 'ro';
  }

  @override
  Future<FirebaseUILocalizations<FirebaseUILocalizationLabels>> load(Locale locale) {
    final flutterFireUILocalizations = FirebaseUILocalizations(locale, RoLocalizations());
    return SynchronousFuture<FirebaseUILocalizations>(flutterFireUILocalizations);
  }

  @override
  bool shouldReload(covariant LocalizationsDelegate<FirebaseUILocalizations<FirebaseUILocalizationLabels>> old) {
    return false;
  }
}

class RoLocalizations extends FirebaseUILocalizationLabels {
  @override
  String get emailInputLabel => 'Email';

  @override
  String get passwordInputLabel => 'Parola';

  @override
  String get signInActionText => 'Conectare';

  @override
  String get registerActionText => 'Inregistrare';

  @override
  String get linkEmailButtonText => 'Mai departe';

  @override
  String get signInWithPhoneButtonText => 'Inregistrare prin SMS';

  @override
  String get signInWithGoogleButtonText => 'Inreistrare prin Google';

  @override
  String get signInWithAppleButtonText => 'Inreistrare prin Apple';

  @override
  String get signInWithFacebookButtonText => 'Inreistrare prin Facebook';

  @override
  String get signInWithTwitterButtonText => 'Inreistrare prin Twitter';

  @override
  String get phoneVerificationViewTitleText => 'Verificare numar telefon';

  @override
  String get verifyPhoneNumberButtonText => 'Verificare telefon';

  @override
  String get verifyCodeButtonText => 'Verificare cod';


  @override
  String get unknownError => 'Eroare necunoscuta';

  @override
  String get smsAutoresolutionFailedError =>
      'Nu s-a putut detecta automat codul SMS. Vă rugăm să introduceți codul manual';

  @override
  String get verifyingSMSCodeText => 'Verificare cod SMS...';

  @override
  String get enterSMSCodeText => 'Introduceți codul SMS';

  @override
  String get emailIsRequiredErrorText => 'Adresa de email este obligatorie';

  @override
  String get isNotAValidEmailErrorText =>
      'Introduceți o adresă de email validă';

  @override
  String get userNotFoundErrorText => 'Contul nu există';

  @override
  String get emailTakenErrorText =>
      'Există deja un cont cu această adresă de email';

  @override
  String get accessDisabledErrorText =>
      'Accesul la acest cont este dezactivat temporar';

  @override
  String get wrongOrNoPasswordErrorText =>
      'Parolă incorectă sau utilizatorul nu are parolă';

  @override
  String get signInText => 'Autentificare';

  @override
  String get registerText => 'Înregistrare';

  @override
  String get registerHintText => 'Nu ai un cont?';

  @override
  String get signInHintText => 'Ai deja un cont?';

  @override
  String get signOutButtonText => 'Deconectare';

  @override
  String get phoneInputLabel => 'Număr de telefon';

  @override
  String get phoneNumberIsRequiredErrorText => 'Numărul de telefon este obligatoriu';

  @override
  String get phoneNumberInvalidErrorText => 'Număr de telefon invalid';

  @override
  String get profile => 'Profil';

  @override
  String get name => 'Nume';

  @override
  String get deleteAccount => 'Ștergeți contul';

  @override
  String get passwordIsRequiredErrorText => 'Parola este obligatorie';

  @override
  String get confirmPasswordIsRequiredErrorText => 'Confirmați parola';

  @override
  String get confirmPasswordDoesNotMatchErrorText => 'Parolele nu se potrivesc';

  @override
  String get confirmPasswordInputLabel => 'Confirmați Parola';

  @override
  String get forgotPasswordButtonLabel => 'Ați uitat parola?';

  @override
  String get forgotPasswordViewTitle => 'Ați uitat parola';

  @override
  String get resetPasswordButtonLabel => 'Resetați parola';

  @override
  String get verifyItsYouText => 'Confirmați că sunteți dumneavoastră';

  @override
  String get differentMethodsSignInTitleText =>
      'Utilizați una dintre metodele de autentificare următoare';

  @override
  String get findProviderForEmailTitleText =>
      'Introduceți adresa de email pentru a continua';

  @override
  String get continueText => 'Continuare';

  @override
  String get countryCode => 'Cod de țară';

  @override
  String get invalidCountryCode => 'Cod de țară invalid';

  @override
  String get chooseACountry => 'Alegeți o țară';

  @override
  String get enableMoreSignInMethods => 'Activați mai multe metode de autentificare';

  @override
  String get signInMethods => 'Metode de autentificare';

  @override
  String get provideEmail => 'Introduceți adresa de email și parola';

  @override
  String get goBackButtonLabel => 'Înapoi';

  @override
  String get passwordResetEmailSentText =>
      'V-am trimis un email cu un link pentru resetarea parolei. Vă rugăm să verificați emailul.';

  @override
  String get forgotPasswordHintText =>
      'Introduceți adresa de email și vă vom trimite un link pentru resetarea parolei';

  @override
  String get emailLinkSignInButtonLabel => 'Autentificare prin link';

  @override
  String get signInWithEmailLinkViewTitleText => 'Autentificare prin link';

  @override
  String get signInWithEmailLinkSentText =>
      'V-am trimis un email cu un link. Vă rugăm să verificați emailul și să accesați linkul pentru autentificare';

  @override
  String get sendLinkButtonLabel => 'Trimiteți linkul';

  @override
  String get arrayLabel => 'tablou';

  @override
  String get booleanLabel => 'boolean';

  @override
  String get mapLabel => 'hartă';

  @override
  String get nullLabel => 'nul';

  @override
  String get numberLabel => 'număr';

  @override
  String get stringLabel => 'șir';

  @override
  String get typeLabel => 'tip';

  @override
  String get valueLabel => 'valoare';

  @override
  String get cancelLabel => 'Anulare';

  @override
  String get updateLabel => 'Actualizare';

  @override
  String get northInitialLabel => 'N';

  @override
  String get southInitialLabel => 'S';

  @override
  String get westInitialLabel => 'V';

  @override
  String get eastInitialLabel => 'E';

  @override
  String get timestampLabel => 'timestamp';

  @override
  String get latitudeLabel => 'longitudine';

  @override
  String get longitudeLabel => 'latitudine';

  @override
  String get geopointLabel => 'geopunct';

  @override
  String get referenceLabel => 'referință';

  @override
  String get credentialAlreadyInUseErrorText =>
      'Acest set de credențiale este deja în uz';

  @override
  String get disable => 'Dezactivare';

  @override
  String get enable => 'Activare';

  @override
  String get mfaTitle => 'Verificare în doi pași';

  @override
  String get off => 'Dezactivat';

  @override
  String get on => 'Activat';

  @override
  String get cancelButtonLabel => 'Anulare';

  @override
  String get checkEmailHintText => 'Validare email';

  @override
  String get confirmDeleteAccountAlertMessage => 'Dupa stergerea contului, acesta nu mai poate fi recuperat!';

  @override
  String get confirmDeleteAccountAlertTitle => 'Stergere cont!';

  @override
  String get confirmDeleteAccountButtonLabel => 'Confirmare';

  @override
  String get confirmUnlinkButtonLabel => 'Confirmare';

  @override
  String get dismissButtonLabel => 'Ignora';

  @override
  String get doneButtonLabel => 'Confirma';

  @override
  String get emailIsNotVerifiedText => 'Adresa email nu este verificata';

  @override
  String get invalidVerificationCodeErrorText => 'Cod de verificare invalid';

  @override
  String get okButtonLabel => 'Ok';

  @override
  String get resendVerificationEmailButtonLabel => 'Retrimite email de verificare';

  @override
  String get ulinkProviderAlertTitle => 'Provider invalid';

  @override
  String get unlinkProviderAlertMessage => 'Provider invalid';

  @override
  String get uploadButtonText => 'Incarca';

  @override
  String get verificationEmailSentText => 'Trimite email verificare';

  @override
  String get verificationEmailSentTextShort => 'Trimite';

  @override
  String get verificationFailedText => 'Verificare esuata';

  @override
  String get verifyEmailTitle => 'Email validare';

  @override
  String get waitingForEmailVerificationText => 'In asteptare email verificare';

  @override
  String get weakPasswordErrorText => 'Parola prea slaba';

  @override
  // TODO: implement sendVerificationEmailLabel
  String get sendVerificationEmailLabel => 'Trimite email de verificare';

}
