{ ... }:

{
  programs.chromium = {
    enable = true;

    extensions = [
      "nngceckbapebfimnlniiiahkandclblb" # bitwarden
      "fhnndedhnphdfnhnalkjiijkeddaoafl" # chatterino+
      "mafcicncghogpdpaieifglifaagndbni" # rogold
      "mnjggcdmjocbbbhaepdhchncahnbgone" # sponsorblock
    ];

    defaultSearchProviderEnabled = true;
    defaultSearchProviderSearchURL = "https://www.google.com/search?q={searchTerms}";
    defaultSearchProviderSuggestURL = "https://www.google.com/complete/search?client=chrome&q={searchTerms}";

    extraOpts = {
      DefaultSearchProviderName = "Google";
      DefaultSearchProviderKeyword = "g";

      # --- passwords/autofill: off (bitwarden) ---
      PasswordManagerEnabled = false;
      PasswordLeakDetectionEnabled = false;
      AutofillAddressEnabled = false;
      AutofillCreditCardEnabled = false;

      # --- telemetry/sync: off ---
      MetricsReportingEnabled = false;
      BrowserSignin = 0;
      SyncDisabled = true;

      # --- network privacy ---
      NetworkPredictionOptions = 2;

      # --- ui ---
      DefaultBrowserSettingEnabled = false;
      PrintHeaderFooter = false;

      # --- languages ---
      ForcedLanguages = [ "ru-RU" "ru" "en-US" "en" ];
      SpellcheckEnabled = true;
      SpellcheckLanguage = [ "ru" "en-US" ];
    };
  };
}
