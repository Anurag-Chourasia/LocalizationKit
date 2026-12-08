import Foundation
import SwiftUI
import XCTest
@testable import LocalizationKit

final class LocalizationKitTests: XCTestCase {
    private var temporaryDirectories: [URL] = []

    override func tearDownWithError() throws {
        let fileManager = FileManager.default
        for directory in temporaryDirectories {
            try? fileManager.removeItem(at: directory)
        }
        temporaryDirectories.removeAll()
        try super.tearDownWithError()
    }

    func testMyTVDisclaimerRetainsCreditsPrivacyAndSupportAcrossLocales() {
        for language in ["en", "fr", "ar"] {
            let provider = LocalizationController(initialLocale: Locale(identifier: language))
            let disclaimer = MyTVStrings(provider: provider).aboutDisclaimerText
            XCTAssertTrue(disclaimer.contains("https://github.com/iptv-org"))
            XCTAssertTrue(disclaimer.contains("Docs/PrivacyInventory.md"))
            XCTAssertTrue(disclaimer.contains("mailto:anuragchourasiaios@gmail.com"))
        }
    }

    func testMotivationDailyDisclaimerRetainsPrivacyAndSupportAcrossLocales() {
        for language in ["en", "fr", "ar"] {
            let provider = LocalizationController(initialLocale: Locale(identifier: language))
            let disclaimer = MotivationStrings(provider: provider).aboutDisclaimer
            XCTAssertTrue(disclaimer.contains("Docs/PrivacyInventory.md"))
            XCTAssertTrue(disclaimer.contains("mailto:anuragchourasiaios@gmail.com"))
        }
    }

    func testShowBookDisclaimerRetainsPrivacyAndSupportAcrossLocales() {
        for language in ["en", "fr", "ar"] {
            let provider = LocalizationController(initialLocale: Locale(identifier: language))
            let disclaimer = ShowBookStrings(provider: provider).profileDisclaimer
            XCTAssertTrue(disclaimer.contains("Docs/PrivacyInventory.md"))
            XCTAssertTrue(disclaimer.contains("mailto:anuragchourasiaios@gmail.com"))
        }
    }

    func testShowBookPresentationStringsResolveAcrossSupportedLocales() {
        for (locale, expected) in [("en", "Loading edition…"),
                                   ("fr", "Chargement de l’édition…"),
                                   ("ar", "جارٍ تحميل الطبعة…")] {
            let controller = LocalizationController(initialLocale: Locale(identifier: locale))
            let strings = ShowBookStrings(provider: controller)
            XCTAssertEqual(strings.loadingEdition, expected)
            XCTAssertFalse(strings.authLoginWelcome.contains("showbook."))
            XCTAssertTrue(strings.authLoginWelcome.contains("\n"))
        }
    }

    func testStringLookupUsesInitialLocale() {
        let controller = LocalizationController(initialLocale: Locale(identifier: "fr"))

        XCTAssertEqual(controller.string("common.cancel"), "Annuler")
        XCTAssertEqual(L10n.Errors.generic(using: controller), "Une erreur est survenue")
    }

    func testStringLookupFallsBackToEnglishWhenTranslationIsMissing() {
        let controller = LocalizationController(
            initialLocale: Locale(identifier: "fr"),
            fallbackLocale: Locale(identifier: "en")
        )

        XCTAssertEqual(controller.pluralizedString("errors.retry_count", count: 0), "No retries left")
    }

    func testMissingKeyFallsBackToTheKeyItself() {
        let controller = LocalizationController(initialLocale: Locale(identifier: "en"))

        XCTAssertEqual(controller.string("missing.key"), "missing.key")
    }

    func testMissingPluralizedKeyFallsBackToTheKeyItself() {
        let controller = LocalizationController(initialLocale: Locale(identifier: "en"))

        XCTAssertEqual(controller.pluralizedString("missing.plural.key", count: 2), "missing.plural.key")
    }

    func testRuntimeLocaleSwitchingChangesResolvedStrings() {
        let controller = LocalizationController(initialLocale: Locale(identifier: "en"))

        XCTAssertEqual(L10n.Common.cancel(using: controller), "Cancel")

        controller.setLocale(Locale(identifier: "fr"))

        XCTAssertEqual(L10n.Common.cancel(using: controller), "Annuler")
    }

    func testInterpolationUsesActiveLocaleTemplates() {
        let controller = LocalizationController(initialLocale: Locale(identifier: "fr"))

        XCTAssertEqual(L10n.Common.welcome(name: "Anurag", using: controller), "Bienvenue, Anurag !")
    }

    func testPluralizationUsesZeroOneAndOtherRules() {
        let controller = LocalizationController(initialLocale: Locale(identifier: "en"))

        XCTAssertEqual(L10n.Errors.retryCount(0, using: controller), "No retries left")
        XCTAssertEqual(L10n.Errors.retryCount(1, using: controller), "1 retry left")
        XCTAssertEqual(L10n.Errors.retryCount(3, using: controller), "3 retries left")
    }

    func testLocaleLanguageFallbackWorksForRegionSpecificLocaleIdentifiers() {
        let controller = LocalizationController(initialLocale: Locale(identifier: "fr_CA"))

        XCTAssertEqual(L10n.Common.cancel(using: controller), "Annuler")
    }

    func testBundleLocatorExposesModuleBundle() {
        XCTAssertFalse(BundleLocator.bundle.bundleURL.path.isEmpty)
    }

    func testGeneratedStringsDeclaresSupportedLocales() {
        XCTAssertEqual(GeneratedStrings.supportedLocales, ["en", "fr", "ar"])
    }

    func testArabicStringsAndRTLDirection() {
        let arabicController = LocalizationController(initialLocale: Locale(identifier: "ar"))
        XCTAssertTrue(arabicController.isRightToLeft)
        XCTAssertEqual(arabicController.string("common.ok"), "موافق")
        XCTAssertEqual(arabicController.string("common.cancel"), "إلغاء")
        XCTAssertEqual(L10n.Auth.signIn(using: arabicController), "تسجيل الدخول")
        XCTAssertEqual(L10n.Auth.createAccount(using: arabicController), "إنشاء حساب")
        XCTAssertEqual(L10n.Account.title(using: arabicController), "الحساب")
        XCTAssertEqual(L10n.Errors.networkUnreachable(using: arabicController), "تم فقد الاتصال بالشبكة. يرجى التحقق من اتصالك بالإنترنت.")

        let englishController = LocalizationController(initialLocale: Locale(identifier: "en"))
        XCTAssertFalse(englishController.isRightToLeft)

        let frenchController = LocalizationController(initialLocale: Locale(identifier: "fr"))
        XCTAssertFalse(frenchController.isRightToLeft)
    }

    func testAuthAndAccountStringsAcrossLocales() {
        let enController = LocalizationController(initialLocale: Locale(identifier: "en"))
        let frController = LocalizationController(initialLocale: Locale(identifier: "fr"))

        XCTAssertEqual(L10n.Auth.signIn(using: enController), "Sign in")
        XCTAssertEqual(L10n.Auth.signIn(using: frController), "Connexion")

        XCTAssertEqual(L10n.Auth.email(using: enController), "Email")
        XCTAssertEqual(L10n.Auth.email(using: frController), "E-mail")

        XCTAssertEqual(L10n.Auth.password(using: enController), "Password")
        XCTAssertEqual(L10n.Auth.password(using: frController), "Mot de passe")

        XCTAssertEqual(L10n.Auth.forgotPassword(using: enController), "Forgot password?")
        XCTAssertEqual(L10n.Auth.forgotPassword(using: frController), "Mot de passe oublié ?")

        XCTAssertEqual(L10n.Account.signOut(using: enController), "Sign out")
        XCTAssertEqual(L10n.Account.signOut(using: frController), "Se déconnecter")

        XCTAssertEqual(L10n.Account.deleteAccount(using: enController), "Delete account")
        XCTAssertEqual(L10n.Account.deleteAccount(using: frController), "Supprimer le compte")
    }

    func testRecoverableErrorsStrings() {
        let controller = LocalizationController(initialLocale: Locale(identifier: "en"))

        XCTAssertEqual(L10n.Errors.networkUnreachable(using: controller), "Network connection lost. Please check your internet connection.")
        XCTAssertEqual(L10n.Errors.invalidCredentials(using: controller), "Invalid email or password. Please try again.")
        XCTAssertEqual(L10n.Errors.sessionExpired(using: controller), "Your session has expired. Please sign in again.")
        XCTAssertEqual(L10n.Errors.recoverableRetry(using: controller), "Try Again")
        XCTAssertEqual(L10n.Errors.recoverableDismiss(using: controller), "Dismiss")
        XCTAssertEqual(L10n.Errors.storeLoadFailed(using: controller), "Storage Unavailable")
    }

    func testPluralizationSuffixesAreDeterministic() {
        XCTAssertEqual(Pluralization.suffix(for: 0), "zero")
        XCTAssertEqual(Pluralization.suffix(for: 1), "one")
        XCTAssertEqual(Pluralization.suffix(for: 99), "other")
    }

    func testLocalizedFormatterReturnsTemplateWhenArgumentsAreEmpty() {
        XCTAssertEqual(
            LocalizedFormatters.interpolate(
                "Hello",
                locale: Locale(identifier: "en"),
                arguments: []
            ),
            "Hello"
        )
    }

    func testLocalizedFormatterInterpolatesArguments() {
        XCTAssertEqual(
            LocalizedFormatters.interpolate(
                "Hello, %@!",
                locale: Locale(identifier: "en"),
                arguments: ["World"]
            ),
            "Hello, World!"
        )
    }

    func testLocalizationProvidingTypedAccessorsResolveCommonStrings() {
        let controller = LocalizationController(initialLocale: Locale(identifier: "en"))

        XCTAssertEqual(L10n.Common.ok(using: controller), "OK")
        XCTAssertEqual(L10n.Common.cancel(using: controller), "Cancel")
    }

    func testMalformedStringsFileFallsBackToKey() throws {
        let bundle = try makeBundle(
            localizationIdentifier: "es",
            contents: "\"broken\" = "
        )
        let controller = LocalizationController(
            initialLocale: Locale(identifier: "es"),
            fallbackLocale: Locale(identifier: "es"),
            bundle: bundle
        )

        XCTAssertEqual(controller.string("broken"), "broken")
    }

    private func makeBundle(localizationIdentifier: String, contents: String) throws -> Bundle {
        let fileManager = FileManager.default
        let root = fileManager.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        let bundleURL = root.appendingPathComponent("TestResources.bundle", isDirectory: true)
        let localizedDirectory = bundleURL.appendingPathComponent("\(localizationIdentifier).lproj", isDirectory: true)

        try fileManager.createDirectory(at: localizedDirectory, withIntermediateDirectories: true)
        temporaryDirectories.append(root)

        let infoPlist = bundleURL.appendingPathComponent("Info.plist")
        let plistContents = """
        <?xml version="1.0" encoding="UTF-8"?>
        <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
        <plist version="1.0">
        <dict>
            <key>CFBundleIdentifier</key>
            <string>com.test.LocalizationKitTests</string>
            <key>CFBundleName</key>
            <string>TestResources</string>
            <key>CFBundlePackageType</key>
            <string>BNDL</string>
        </dict>
        </plist>
        """
        try plistContents.write(to: infoPlist, atomically: true, encoding: .utf8)

        let stringsFile = localizedDirectory.appendingPathComponent("Localizable.strings")
        try contents.write(to: stringsFile, atomically: true, encoding: .utf8)

        guard let bundle = Bundle(url: bundleURL) else {
            XCTFail("Failed to create bundle at \(bundleURL.path)")
            throw NSError(domain: "LocalizationKitTests", code: 1)
        }

        return bundle
    }
}

extension LocalizationKitTests {
    func testMultiDomainScopedContextsResolveCorrectly() {
        let controller = LocalizationController(initialLocale: Locale(identifier: "en"))

        let motivation = LocalizedContext<MotivationDomain>(provider: controller)
        XCTAssertEqual(motivation.domain.motivationAppName, "Motivation Daily")
        XCTAssertEqual(motivation.domain.favourites, "Favourites")
        XCTAssertEqual(motivation.domain.imageNotAvailable, "Image not available")
        XCTAssertEqual(motivation.common.ok, "OK")
        XCTAssertEqual(motivation.common.share, "Share")

        let myTV = LocalizedContext<MyTVDomain>(provider: controller)
        XCTAssertEqual(myTV.domain.appName, "My TV")
        XCTAssertEqual(myTV.domain.allChannels, "All Channels")

        let showBook = LocalizedContext<ShowBookDomain>(provider: controller)
        XCTAssertEqual(showBook.domain.appName, "Show Book")
        XCTAssertEqual(showBook.domain.discover, "Discover")
    }

    func testDirectKeyPathSubscriptAccess() {
        let controller = LocalizationController(initialLocale: Locale(identifier: "en"))
        let motivation = LocalizedContext<MotivationDomain>(provider: controller)

        // Direct KeyPath Subscript: l10n[\.key]
        XCTAssertEqual(motivation[\.motivationAppName], "Motivation Daily")
        XCTAssertEqual(motivation[\.favourites], "Favourites")
        XCTAssertEqual(motivation[\.imageNotAvailable], "Image not available")
        XCTAssertEqual(motivation[\.share], "Share")
        XCTAssertEqual(motivation[\.ok], "OK")

        // Dynamic member lookup: l10n.key
        XCTAssertEqual(motivation.motivationAppName, "Motivation Daily")
        XCTAssertEqual(motivation.favourites, "Favourites")

        let myTV = LocalizedContext<MyTVDomain>(provider: controller)
        XCTAssertEqual(myTV[\.appName], "My TV")
        XCTAssertEqual(myTV[\.allChannels], "All Channels")
        XCTAssertEqual(myTV[\.share], "Share")

        let showBook = LocalizedContext<ShowBookDomain>(provider: controller)
        XCTAssertEqual(showBook[\.appName], "Show Book")
        XCTAssertEqual(showBook[\.discover], "Discover")
        XCTAssertEqual(showBook[\.savedBooks], "Saved books")
    }

    func testDeveloperSettingsStrings() {
        let controller = LocalizationController(initialLocale: Locale(identifier: "en"))
        let common = CommonStrings(provider: controller)

        XCTAssertEqual(common.developerSettingsTitle, "Developer Settings")
        XCTAssertEqual(common.developerQuickPresets, "Quick presets")
        XCTAssertEqual(common.developerPresetShowcase, "Showcase (Populated)")
        XCTAssertEqual(common.developerPresetEmpty, "Empty State (Zero Results)")
        XCTAssertEqual(common.developerPresetOffline, "Offline Resilience")
        XCTAssertEqual(common.developerSupport, "Developer Support")
        XCTAssertEqual(common.developerPrivacyPolicy, "Privacy Policy")
        XCTAssertEqual(common.developerResetSettings, "Reset developer settings")
    }

    func testMultiDomainContextRTLArabic() {
        let controller = LocalizationController(initialLocale: Locale(identifier: "ar"))
        let motivation = LocalizedContext<MotivationDomain>(provider: controller)
        XCTAssertEqual(motivation.domain.motivationAppName, "التحفيز اليومي")
        XCTAssertEqual(motivation.domain.imageNotAvailable, "الصورة غير متوفرة")
        XCTAssertEqual(motivation.common.share, "مشاركة")
    }

    func testSemanticErrorsAndAuthNoticesAcrossLocales() {
        for (localeId, expectedConfirm, expectedStatus, expectedShowBookURL) in [
            ("en", "Check your email to confirm your account.", "Network error (status: 503).", "Invalid URL"),
            ("fr", "Consultez vos e-mails pour confirmer votre compte.", "Erreur réseau (statut : 503).", "URL invalide"),
            ("ar", "تحقق من بريدك الإلكتروني لتأكيد حسابك.", "خطأ في الشبكة (الحالة: 503).", "عنوان URL غير صالح")
        ] {
            let controller = LocalizationController(initialLocale: Locale(identifier: localeId))
            let motivation = LocalizedContext<MotivationDomain>(provider: controller)
            let showBook = LocalizedContext<ShowBookDomain>(provider: controller)

            XCTAssertEqual(L10n.Auth.confirmEmailNotice(using: controller), expectedConfirm)
            XCTAssertFalse(L10n.Auth.accountDeletedNotice(using: controller).isEmpty)
            XCTAssertFalse(L10n.Auth.passwordResetSentNotice(using: controller).isEmpty)
            XCTAssertFalse(L10n.Auth.passwordUpdatedNotice(using: controller).isEmpty)

            XCTAssertEqual(motivation.string(\.errorNetworkStatus, arguments: [503]), expectedStatus)
            XCTAssertFalse(motivation.domain.errorInvalidUrl.isEmpty)
            XCTAssertFalse(motivation.domain.errorBlocked.isEmpty)
            XCTAssertFalse(motivation.domain.errorNotFound.isEmpty)
            XCTAssertFalse(motivation.domain.errorRateLimited.isEmpty)
            XCTAssertFalse(motivation.domain.errorServerUnavailable.isEmpty)
            XCTAssertFalse(motivation.domain.errorInvalidResponse.isEmpty)
            XCTAssertFalse(motivation.domain.errorImageLoadFailed.isEmpty)
            XCTAssertFalse(motivation.domain.errorDecoding.isEmpty)
            XCTAssertFalse(motivation.domain.errorStorage.isEmpty)
            XCTAssertFalse(motivation.domain.errorImageNotReady.isEmpty)
            XCTAssertFalse(motivation.domain.errorEmptyResponse.isEmpty)
            XCTAssertFalse(motivation.domain.recoveryRateLimited.isEmpty)
            XCTAssertFalse(motivation.domain.recoveryServerUnavailable.isEmpty)
            XCTAssertFalse(motivation.domain.recoveryNetwork.isEmpty)
            XCTAssertFalse(motivation.domain.recoveryRefresh.isEmpty)
            XCTAssertFalse(motivation.domain.recoveryStorage.isEmpty)

            XCTAssertEqual(showBook.domain.errorInvalidUrl, expectedShowBookURL)
            XCTAssertFalse(showBook.domain.errorNoDataReceived.isEmpty)
        }
    }

    func testSharedUICopyProfileAndLayoutStringsAcrossLocales() {
        for (localeId, expectedUnavailable, expectedProfileTitle, expectedLayoutList) in [
            ("en", "Sign-in is unavailable", "App Information", "List"),
            ("fr", "La connexion est indisponible", "Informations sur l’application", "Liste"),
            ("ar", "تسجيل الدخول غير متاح", "معلومات التطبيق", "قائمة")
        ] {
            let controller = LocalizationController(initialLocale: Locale(identifier: localeId))
            let common = CommonStrings(provider: controller)
            let showBook = ShowBookStrings(provider: controller)

            XCTAssertEqual(L10n.Auth.unavailableTitle(using: controller), expectedUnavailable)
            XCTAssertFalse(L10n.Auth.unavailableMessage(using: controller).isEmpty)
            XCTAssertFalse(L10n.Auth.unavailableDebugConfiguration(using: controller).isEmpty)
            XCTAssertTrue(L10n.Auth.continueWith(provider: "Apple", using: controller).contains("Apple"))
            XCTAssertFalse(common.authBrandMytvSubtitle.isEmpty)
            XCTAssertFalse(common.authBrandShowbookSubtitle.isEmpty)
            XCTAssertFalse(common.authBrandMotivationDailySubtitle.isEmpty)

            XCTAssertEqual(L10n.Profile.appInformation(using: controller), expectedProfileTitle)
            XCTAssertFalse(L10n.Profile.version(using: controller).isEmpty)
            XCTAssertFalse(L10n.Profile.disclaimer(using: controller).isEmpty)
            XCTAssertFalse(L10n.Profile.social(using: controller).isEmpty)
            XCTAssertFalse(L10n.Profile.readMore(using: controller).isEmpty)
            XCTAssertFalse(L10n.Profile.showLess(using: controller).isEmpty)
            XCTAssertFalse(L10n.Profile.linkHint(using: controller).isEmpty)
            XCTAssertFalse(L10n.Profile.errorTitle(using: controller).isEmpty)
            XCTAssertFalse(L10n.Profile.errorMessage(using: controller).isEmpty)
            XCTAssertFalse(L10n.Profile.okay(using: controller).isEmpty)

            XCTAssertEqual(L10n.Layout.list(using: controller), expectedLayoutList)
            XCTAssertFalse(L10n.Layout.title(using: controller).isEmpty)
            XCTAssertFalse(L10n.Layout.grid(using: controller).isEmpty)

            XCTAssertTrue(showBook.profileDisclaimer.contains("https://openlibrary.org"))
            XCTAssertTrue(showBook.profileDisclaimer.contains("Docs/PrivacyInventory.md"))
        }
    }

    private struct MockCustomStrings: Sendable {
        let greeting: String
    }

    private enum MockCustomDomain: LocalizationDomain {
        typealias Strings = MockCustomStrings
        static let domainIdentifier = "mock_custom"

        static func makeStrings(provider: LocalizationProviding) -> MockCustomStrings {
            MockCustomStrings(greeting: provider.string("common.ok"))
        }
    }

    func testCustomDomainCompileTimeMakeStrings() {
        let controller = LocalizationController(initialLocale: Locale(identifier: "en"))
        let context = LocalizedContext<MockCustomDomain>(provider: controller)
        XCTAssertEqual(context.domain.greeting, "OK")
    }

    func testEnvironmentValuesProvideConsistentLocalization() {
        let env = EnvironmentValues()
        XCTAssertNotNil(env.localizationProvider)
        XCTAssertEqual(env.commonL10n.ok, "OK")
        XCTAssertEqual(env.motivationL10n.favourites, "Favourites")
        XCTAssertEqual(env.myTVL10n.appName, "My TV")
        XCTAssertEqual(env.showBookL10n.appName, "Show Book")

        let customDomainContext = env[MockCustomDomain.self]
        XCTAssertEqual(customDomainContext.domain.greeting, "OK")
    }

    func testEnvironmentValuesWithCustomProvider() {
        let customController = LocalizationController(initialLocale: Locale(identifier: "fr"))
        var env = EnvironmentValues()
        env.localizationProvider = customController

        XCTAssertEqual(env[MockCustomDomain.self].domain.greeting, "OK")
        XCTAssertEqual(env[ShowBookDomain.self].domain.appName, "Show Book")
    }

    @MainActor
    func testViewLocalizationModifiersCompile() {
        let controller = LocalizationController(initialLocale: Locale(identifier: "fr"))
        let showBook = LocalizedContext<ShowBookDomain>(provider: controller)

        _ = Text("Test")
            .localizationProvider(controller)
            .localizedContext(showBook)
    }

    @MainActor
    func testKeyPathControlInitializersAndModifiers() {
        // LabeledContent
        _ = LabeledContent(\.allChannels, value: "1.0")
        _ = LabeledContent(\.allChannels) { Text("1.0") }
        _ = LabeledContent(\.discover, value: "1.0")
        _ = LabeledContent(\.discover) { Text("1.0") }
        _ = LabeledContent(\.motivationAppName, value: "1.0")
        _ = LabeledContent(\.motivationAppName) { Text("1.0") }
        _ = LabeledContent(\.ok, value: "Done")
        _ = LabeledContent(\.ok) { Text("Done") }

        // TextField & SecureField
        var text = ""
        let binding = Binding(get: { text }, set: { text = $0 })
        _ = TextField(\.allChannels, text: binding)
        _ = TextField(\.allChannels, text: binding, promptKeyPath: \.allChannels)
        _ = TextField(\.allChannels, text: binding, promptKeyPath: \.ok)
        _ = TextField(\.discover, text: binding)
        _ = TextField(\.discover, text: binding, promptKeyPath: \.discover)
        _ = TextField(\.discover, text: binding, promptKeyPath: \.ok)
        _ = TextField(\.motivationAppName, text: binding)
        _ = TextField(\.motivationAppName, text: binding, promptKeyPath: \.motivationAppName)
        _ = TextField(\.motivationAppName, text: binding, promptKeyPath: \.ok)
        _ = TextField(\.ok, text: binding)
        _ = TextField(\.ok, text: binding, promptKeyPath: \.ok)

        _ = SecureField(\.allChannels, text: binding)
        _ = SecureField(\.allChannels, text: binding, promptKeyPath: \.allChannels)
        _ = SecureField(\.allChannels, text: binding, promptKeyPath: \.ok)
        _ = SecureField(\.discover, text: binding)
        _ = SecureField(\.discover, text: binding, promptKeyPath: \.discover)
        _ = SecureField(\.discover, text: binding, promptKeyPath: \.ok)
        _ = SecureField(\.motivationAppName, text: binding)
        _ = SecureField(\.motivationAppName, text: binding, promptKeyPath: \.motivationAppName)
        _ = SecureField(\.motivationAppName, text: binding, promptKeyPath: \.ok)
        _ = SecureField(\.ok, text: binding)
        _ = SecureField(\.ok, text: binding, promptKeyPath: \.ok)

        // Toggle
        var isOn = false
        let toggleBinding = Binding(get: { isOn }, set: { isOn = $0 })
        _ = Toggle(\.allChannels, isOn: toggleBinding)
        _ = Toggle(\.discover, isOn: toggleBinding)
        _ = Toggle(\.motivationAppName, isOn: toggleBinding)
        _ = Toggle(\.ok, isOn: toggleBinding)

        // Picker
        var selection = 0
        let selectionBinding = Binding(get: { selection }, set: { selection = $0 })
        _ = Picker(\.allChannels, selection: selectionBinding) { Text("1") }
        _ = Picker(\.discover, selection: selectionBinding) { Text("1") }
        _ = Picker(\.motivationAppName, selection: selectionBinding) { Text("1") }
        _ = Picker(\.ok, selection: selectionBinding) { Text("1") }

        // NavigationLink
        _ = NavigationLink(\.allChannels, destination: Text("Detail"))
        _ = NavigationLink(\.allChannels, value: 42)
        _ = NavigationLink(\.discover, destination: Text("Detail"))
        _ = NavigationLink(\.discover, value: 42)
        _ = NavigationLink(\.motivationAppName, destination: Text("Detail"))
        _ = NavigationLink(\.motivationAppName, value: 42)
        _ = NavigationLink(\.ok, destination: Text("Detail"))
        _ = NavigationLink(\.ok, value: 42)

        // Modifiers
        _ = Text("Sample")
            .navigationTitle(\.allChannels)
            .navigationTitle(\.discover)
            .navigationTitle(\.motivationAppName)
            .navigationTitle(\.ok)
            .accessibilityValue(\.allChannels)
            .accessibilityValue(\.discover)
            .accessibilityValue(\.motivationAppName)
            .accessibilityValue(\.ok)
            .searchable(text: binding, prompt: \.allChannels)
            .searchable(text: binding, prompt: \.discover)
            .searchable(text: binding, prompt: \.motivationAppName)
            .searchable(text: binding, prompt: \.ok)
    }

    @MainActor
    func testKeyPathAlertsAndConfirmationDialogs() {
        var isPresented = false
        let binding = Binding(get: { isPresented }, set: { isPresented = $0 })

        // Alerts across all domains
        _ = Text("AlertTest")
            .alert(\.allChannels, isPresented: binding) {
                Button(\.ok) {}
            }
            .alert(\.allChannels, isPresented: binding, actions: {
                Button(\.ok) {}
            }, message: {
                Text(\.allChannels)
            })
            .alert(\.discover, isPresented: binding) {
                Button(\.ok) {}
            }
            .alert(\.discover, isPresented: binding, actions: {
                Button(\.ok) {}
            }, message: {
                Text(\.discover)
            })
            .alert(\.motivationAppName, isPresented: binding) {
                Button(\.ok) {}
            }
            .alert(\.motivationAppName, isPresented: binding, actions: {
                Button(\.ok) {}
            }, message: {
                Text(\.motivationAppName)
            })
            .alert(\.ok, isPresented: binding) {
                Button(\.ok) {}
            }
            .alert(\.ok, isPresented: binding, actions: {
                Button(\.ok) {}
            }, message: {
                Text(\.ok)
            })

        // ConfirmationDialogs across all domains
        _ = Text("DialogTest")
            .confirmationDialog(\.allChannels, isPresented: binding) {
                Button(\.ok) {}
            }
            .confirmationDialog(\.allChannels, isPresented: binding, actions: {
                Button(\.ok) {}
            }, message: {
                Text(\.allChannels)
            })
            .confirmationDialog(\.discover, isPresented: binding) {
                Button(\.ok) {}
            }
            .confirmationDialog(\.discover, isPresented: binding, actions: {
                Button(\.ok) {}
            }, message: {
                Text(\.discover)
            })
            .confirmationDialog(\.motivationAppName, isPresented: binding) {
                Button(\.ok) {}
            }
            .confirmationDialog(\.motivationAppName, isPresented: binding, actions: {
                Button(\.ok) {}
            }, message: {
                Text(\.motivationAppName)
            })
            .confirmationDialog(\.ok, isPresented: binding) {
                Button(\.ok) {}
            }
            .confirmationDialog(\.ok, isPresented: binding, actions: {
                Button(\.ok) {}
            }, message: {
                Text(\.ok)
            })

        // Alert.Button across domains
        _ = Alert.Button.default(\.ok)
        _ = Alert.Button.cancel(\.ok)
        _ = Alert.Button.destructive(\.ok)
        _ = Alert.Button.default(\.allChannels)
        _ = Alert.Button.cancel(\.allChannels)
        _ = Alert.Button.destructive(\.allChannels)
        _ = Alert.Button.default(\.discover)
        _ = Alert.Button.cancel(\.discover)
        _ = Alert.Button.destructive(\.discover)
        _ = Alert.Button.default(\.motivationAppName)
        _ = Alert.Button.cancel(\.motivationAppName)
        _ = Alert.Button.destructive(\.motivationAppName)
    }

    func testFormatArgumentKeyPathAPI() {
        let controller = LocalizationController(initialLocale: Locale(identifier: "en"))
        let motivation = LocalizedContext<MotivationDomain>(provider: controller)
        let showBook = LocalizedContext<ShowBookDomain>(provider: controller)

        // Context-level format-argument calls
        XCTAssertEqual(motivation.string(\.themeMenu, arguments: ["Emerald"]), "Accent: Emerald")
        XCTAssertEqual(motivation.string(\.themeMenu, "Emerald"), "Accent: Emerald")
        XCTAssertEqual(showBook.string(\.detailsFor, arguments: ["Swift 6"]), "Details for Swift 6")
        XCTAssertEqual(motivation.string(\.welcome, arguments: ["Anurag"]), "Welcome, Anurag!")
        XCTAssertEqual(motivation.common.string(\.welcome, arguments: ["Anurag"]), "Welcome, Anurag!")

        // String initializers with KeyPath and arguments
        let motivationStr = String(\.themeMenu, arguments: ["Blue"], in: motivation)
        XCTAssertEqual(motivationStr, "Accent: Blue")

        let showBookStr = String(\.detailsFor, arguments: ["Algorithms"], in: showBook)
        XCTAssertEqual(showBookStr, "Details for Algorithms")

        let commonStr = String(\.welcome, arguments: ["Anurag"], in: motivation.common)
        XCTAssertEqual(commonStr, "Welcome, Anurag!")
    }

    @MainActor
    func testTextFormatArgumentInitializers() {
        let controller = LocalizationController(initialLocale: Locale(identifier: "en"))
        let motivation = LocalizedContext<MotivationDomain>(provider: controller)
        let showBook = LocalizedContext<ShowBookDomain>(provider: controller)

        _ = Text(\.themeMenu, arguments: ["Ruby"], in: motivation)
        _ = Text(\.detailsFor, arguments: ["Book"], in: showBook)
        _ = Text(\.welcome, arguments: ["User"], in: motivation.common)
    }

    func testUIComponentsKitStringsAcrossLocales() {
        for (localeId, expectedTitle, expectedSystem, expectedPlay, expectedLoading, expectedOffline) in [
            ("en", "Appearance", "System", "Play", "Loading…", "Offline"),
            ("fr", "Apparence", "Système", "Lecture", "Chargement…", "Hors ligne"),
            ("ar", "المظهر", "النظام", "تشغيل", "جارٍ التحميل…", "غير متصل")
        ] {
            let controller = LocalizationController(initialLocale: Locale(identifier: localeId))
            let common = CommonStrings(provider: controller)

            // Appearance
            XCTAssertEqual(common.appearanceTitle, expectedTitle)
            XCTAssertEqual(common.appearanceSystem, expectedSystem)
            XCTAssertFalse(common.appearanceLight.isEmpty)
            XCTAssertFalse(common.appearanceDark.isEmpty)
            XCTAssertEqual(L10n.Appearance.title(using: controller), expectedTitle)
            XCTAssertEqual(L10n.Appearance.system(using: controller), expectedSystem)
            XCTAssertFalse(L10n.Appearance.light(using: controller).isEmpty)
            XCTAssertFalse(L10n.Appearance.dark(using: controller).isEmpty)

            // Loading & Offline
            XCTAssertEqual(common.loading, expectedLoading)
            XCTAssertEqual(common.offline, expectedOffline)
            XCTAssertFalse(common.offlineMessage.isEmpty)

            // Playback
            XCTAssertEqual(common.playbackPlay, expectedPlay)
            XCTAssertFalse(common.playbackPause.isEmpty)
            XCTAssertFalse(common.playbackStop.isEmpty)
            XCTAssertFalse(common.playbackReplay.isEmpty)
            XCTAssertFalse(common.playbackLive.isEmpty)
            XCTAssertFalse(common.playbackMute.isEmpty)
            XCTAssertFalse(common.playbackUnmute.isEmpty)
            XCTAssertEqual(L10n.Playback.play(using: controller), expectedPlay)
            XCTAssertFalse(L10n.Playback.pause(using: controller).isEmpty)
            XCTAssertFalse(L10n.Playback.stop(using: controller).isEmpty)
            XCTAssertFalse(L10n.Playback.replay(using: controller).isEmpty)
            XCTAssertFalse(L10n.Playback.live(using: controller).isEmpty)
            XCTAssertFalse(L10n.Playback.mute(using: controller).isEmpty)
            XCTAssertFalse(L10n.Playback.unmute(using: controller).isEmpty)

            // Toggle
            XCTAssertFalse(common.toggleSelected.isEmpty)
            XCTAssertFalse(common.toggleUnselected.isEmpty)

            // Empty & Error states
            XCTAssertFalse(common.emptyTitle.isEmpty)
            XCTAssertFalse(common.emptyMessage.isEmpty)
            XCTAssertFalse(common.errorTitle.isEmpty)
            XCTAssertFalse(common.errorMessage.isEmpty)
        }
    }

    func testMyTVCategoriesAndDeveloperStringsAcrossLocales() {
        for (localeId, expectedAnimation, expectedNews, expectedSports, expectedAdult, expectedApply) in [
            ("en", "🎞 Animation", "📰 News", "🏆 Sports", "🔞 Adult", "Apply and close"),
            ("fr", "🎞 Animation", "📰 Actualités", "🏆 Sports", "🔞 Adulte", "Appliquer et fermer"),
            ("ar", "🎞 رسوم متحركة", "📰 أخبار", "🏆 رياضة", "🔞 للكبار", "تطبيق وإغلاق")
        ] {
            let controller = LocalizationController(initialLocale: Locale(identifier: localeId))
            let mytv = MyTVStrings(provider: controller)

            XCTAssertEqual(mytv.categoryAnimation, expectedAnimation)
            XCTAssertEqual(mytv.categoryNews, expectedNews)
            XCTAssertEqual(mytv.categorySports, expectedSports)
            XCTAssertEqual(mytv.categoryAdult, expectedAdult)
            XCTAssertEqual(mytv.applyAndClose, expectedApply)
            XCTAssertFalse(mytv.developerCacheEmpty.isEmpty)
            XCTAssertFalse(mytv.developerCacheSummary.isEmpty)

            // Verify all 30 categories resolve non-empty
            let allCategories = [
                mytv.categoryAnimation, mytv.categoryAuto, mytv.categoryBusiness, mytv.categoryClassic,
                mytv.categoryComedy, mytv.categoryCooking, mytv.categoryCulture, mytv.categoryDocumentary,
                mytv.categoryEducation, mytv.categoryEntertainment, mytv.categoryFamily, mytv.categoryGeneral,
                mytv.categoryInteractive, mytv.categoryKids, mytv.categoryLegislative, mytv.categoryLifestyle,
                mytv.categoryMovies, mytv.categoryMusic, mytv.categoryNews, mytv.categoryOutdoor,
                mytv.categoryPublic, mytv.categoryRelax, mytv.categoryReligious, mytv.categoryScience,
                mytv.categorySeries, mytv.categoryShop, mytv.categorySports, mytv.categoryTravel,
                mytv.categoryWeather, mytv.categoryAdult
            ]
            XCTAssertEqual(allCategories.count, 30)
            XCTAssertTrue(allCategories.allSatisfy { !$0.isEmpty })
        }
    }

    func testShowBookDomainAdditionsAcrossLocales() {
        for (localeId, expectedApply, expectedStorageError, expectedNoRecord) in [
            ("en", "Apply and close", "Library storage is temporarily unavailable. Your saved data is intact.", "No record found"),
            ("fr", "Appliquer et fermer", "Le stockage de la bibliothèque est temporairement indisponible. Vos données enregistrées sont intactes.", "Aucun enregistrement trouvé"),
            ("ar", "تطبيق وإغلاق", "مساحة تخزين المكتبة غير متوفرة مؤقتًا. بياناتك المحفوظة سليمة.", "لم يتم العثور على أي سجل")
        ] {
            let controller = LocalizationController(initialLocale: Locale(identifier: localeId))
            let showBook = ShowBookStrings(provider: controller)

            XCTAssertEqual(showBook.applyAndClose, expectedApply)
            XCTAssertEqual(showBook.errorStorageUnavailable, expectedStorageError)
            XCTAssertEqual(showBook.errorNoRecordFound, expectedNoRecord)
            XCTAssertFalse(showBook.errorNoIdentifier.isEmpty)
            XCTAssertFalse(showBook.developerCacheEmpty.isEmpty)
            XCTAssertFalse(showBook.developerCacheSummary.isEmpty)
        }
    }

    func testMotivationDailyDomainAdditionsAcrossLocales() {
        for (localeId, expectedApply, expectedRole, expectedTemplatePrefix) in [
            ("en", "Apply and close", "iOS Developer", "✨ \""),
            ("fr", "Appliquer et fermer", "Développeur iOS", "✨ «"),
            ("ar", "تطبيق وإغلاق", "مطور iOS", "✨ \"")
        ] {
            let controller = LocalizationController(initialLocale: Locale(identifier: localeId))
            let motivation = MotivationStrings(provider: controller)

            XCTAssertEqual(motivation.applyAndClose, expectedApply)
            XCTAssertEqual(motivation.developerRole, expectedRole)
            XCTAssertTrue(motivation.shareTemplate.hasPrefix(expectedTemplatePrefix))
            XCTAssertFalse(motivation.appDescription.isEmpty)
            XCTAssertFalse(motivation.developerCacheEmpty.isEmpty)
            XCTAssertFalse(motivation.developerCacheSummary.isEmpty)
        }
    }

    func testPasswordResetAndProfileSavedStringsAcrossLocales() {
        let expectations: [(String, [KeyPath<CommonStrings, String>: (String, String)])] = [
            (
                "en",
                [
                    \.authButtonVerifyPassword: ("auth.button.verify_password", "Verify Password"),
                    \.authButtonSendResetLink: ("auth.button.send_reset_link", "Send Reset Link"),
                    \.authInstructionTooManyPasswordAttempts: (
                        "auth.instruction.too_many_password_attempts",
                        "Too many incorrect attempts. You can send a password reset link to your email."
                    ),
                    \.errorsInvalidCurrentPassword: (
                        "errors.invalid_current_password",
                        "Incorrect current password. Please try again."
                    ),
                    \.errorsResetLinkExpired: (
                        "errors.reset_link_expired",
                        "This password reset link is invalid or has expired. Please request a new one."
                    ),
                    \.authStatusProfileSaved: ("auth.status.profile_saved", "Profile saved")
                ]
            ),
            (
                "fr",
                [
                    \.authButtonVerifyPassword: ("auth.button.verify_password", "Vérifier le mot de passe"),
                    \.authButtonSendResetLink: (
                        "auth.button.send_reset_link",
                        "Envoyer le lien de réinitialisation"
                    ),
                    \.authInstructionTooManyPasswordAttempts: (
                        "auth.instruction.too_many_password_attempts",
                        "Trop de tentatives incorrectes. "
                            + "Vous pouvez envoyer un lien de réinitialisation de mot de passe "
                            + "à votre adresse e-mail."
                    ),
                    \.errorsInvalidCurrentPassword: (
                        "errors.invalid_current_password",
                        "Mot de passe actuel incorrect. Veuillez réessayer."
                    ),
                    \.errorsResetLinkExpired: (
                        "errors.reset_link_expired",
                        "Ce lien de réinitialisation de mot de passe est invalide ou a expiré. "
                            + "Veuillez en demander un nouveau."
                    ),
                    \.authStatusProfileSaved: ("auth.status.profile_saved", "Profil enregistré")
                ]
            ),
            (
                "ar",
                [
                    \.authButtonVerifyPassword: ("auth.button.verify_password", "التحقق من كلمة المرور"),
                    \.authButtonSendResetLink: ("auth.button.send_reset_link", "إرسال رابط إعادة التعيين"),
                    \.authInstructionTooManyPasswordAttempts: (
                        "auth.instruction.too_many_password_attempts",
                        "محاولات خاطئة كثيرة جداً. "
                            + "يمكنك إرسال رابط إعادة تعيين كلمة المرور إلى بريدك الإلكتروني."
                    ),
                    \.errorsInvalidCurrentPassword: (
                        "errors.invalid_current_password",
                        "كلمة المرور الحالية غير صحيحة. يرجى المحاولة مرة أخرى."
                    ),
                    \.errorsResetLinkExpired: (
                        "errors.reset_link_expired",
                        "رابط إعادة تعيين كلمة المرور هذا غير صالح أو منتهي الصلاحية. يرجى طلب رابط جديد."
                    ),
                    \.authStatusProfileSaved: ("auth.status.profile_saved", "تم حفظ الملف الشخصي")
                ]
            )
        ]

        for (localeId, expectedEntries) in expectations {
            let controller = LocalizationController(initialLocale: Locale(identifier: localeId))
            let common = CommonStrings(provider: controller)
            for (keyPath, (rawKey, expectedValue)) in expectedEntries {
                XCTAssertEqual(common[keyPath: keyPath], expectedValue)
                XCTAssertEqual(controller.string(rawKey), expectedValue)
                XCTAssertEqual(String(keyPath, in: common), expectedValue)
            }
        }
    }

    func testDeleteAccountConfirmationMessageAcrossLocales() {
        let expectations: [(String, String)] = [
            (
                "en",
                "This will permanently delete your account and associated cloud data across all "
                    + "ecosystem apps (MyTV, ShowBook, and Motivation Daily) and sign you out of them. "
                    + "You cannot undo this action."
            ),
            (
                "fr",
                "Cette action supprimera définitivement votre compte et les données cloud associées "
                    + "dans toutes les apps de l’écosystème (MyTV, ShowBook et Motivation Daily) "
                    + "et vous en déconnectera. Cette action est irréversible."
            ),
            (
                "ar",
                "سيؤدي هذا إلى حذف حسابك وبياناتك السحابية المرتبطة نهائيًا عبر جميع تطبيقات المنظومة "
                    + "(MyTV وShowBook وMotivation Daily) وتسجيل خروجك منها. لا يمكنك التراجع عن هذا الإجراء."
            )
        ]

        for (localeId, expectedMessage) in expectations {
            let controller = LocalizationController(initialLocale: Locale(identifier: localeId))
            let common = CommonStrings(provider: controller)
            let resolved = common.accountDeleteConfirmationMessage
            XCTAssertEqual(resolved, expectedMessage)
            XCTAssertEqual(controller.string("account.delete_confirmation_message"), expectedMessage)
            XCTAssertEqual(String(\.accountDeleteConfirmationMessage, in: common), expectedMessage)
            XCTAssertTrue(resolved.contains("MyTV"))
            XCTAssertTrue(resolved.contains("ShowBook"))
            XCTAssertTrue(resolved.contains("Motivation Daily"))
        }
    }

    func testCrossAppSSOStringsAndFormattingAcrossLocales() {
        let expectations: [(String, [KeyPath<CommonStrings, String>: (String, String)])] = [
            (
                "en",
                [
                    \.authSsoContinueWith: ("auth.sso.continue_with", "Continue with %@"),
                    \.authSsoConfirmTitle: ("auth.sso.confirm_title", "Sign in to %@?"),
                    \.authSsoConfirmMessage: (
                        "auth.sso.confirm_message",
                        "Continue signing in to %1$@ using your %2$@ account (%3$@)?"
                    ),
                    \.authSsoConfirmAction: ("auth.sso.confirm_action", "Continue"),
                    \.authSsoUnavailable: (
                        "auth.sso.unavailable",
                        "The selected app is no longer signed in. Please sign in again."
                    ),
                    \.authSsoFailed: (
                        "auth.sso.failed",
                        "Could not complete cross-app sign-in. Please try again."
                    )
                ]
            ),
            (
                "fr",
                [
                    \.authSsoContinueWith: ("auth.sso.continue_with", "Continuer avec %@"),
                    \.authSsoConfirmTitle: ("auth.sso.confirm_title", "Se connecter à %@ ?"),
                    \.authSsoConfirmMessage: (
                        "auth.sso.confirm_message",
                        "Continuer la connexion à %1$@ avec votre compte %2$@ (%3$@) ?"
                    ),
                    \.authSsoConfirmAction: ("auth.sso.confirm_action", "Continuer"),
                    \.authSsoUnavailable: (
                        "auth.sso.unavailable",
                        "L’application sélectionnée n’est plus connectée. Veuillez vous reconnecter."
                    ),
                    \.authSsoFailed: (
                        "auth.sso.failed",
                        "Impossible de finaliser la connexion entre applications. Veuillez réessayer."
                    )
                ]
            ),
            (
                "ar",
                [
                    \.authSsoContinueWith: ("auth.sso.continue_with", "المتابعة باستخدام %@"),
                    \.authSsoConfirmTitle: ("auth.sso.confirm_title", "تسجيل الدخول إلى %@؟"),
                    \.authSsoConfirmMessage: (
                        "auth.sso.confirm_message",
                        "هل تريد متابعة تسجيل الدخول إلى %1$@ باستخدام حسابك في %2$@ (%3$@)؟"
                    ),
                    \.authSsoConfirmAction: ("auth.sso.confirm_action", "متابعة"),
                    \.authSsoUnavailable: (
                        "auth.sso.unavailable",
                        "لم يعد التطبيق المحدد مسجلاً للدخول. يرجى تسجيل الدخول مرة أخرى."
                    ),
                    \.authSsoFailed: (
                        "auth.sso.failed",
                        "تعذر إكمال تسجيل الدخول عبر التطبيقات. يرجى المحاولة مرة أخرى."
                    )
                ]
            )
        ]

        let formattedExpectations: [(String, String, String, String)] = [
            (
                "en",
                "Continue with MyTV",
                "Sign in to ShowBook?",
                "Continue signing in to ShowBook using your MyTV account (user@example.com)?"
            ),
            (
                "fr",
                "Continuer avec MyTV",
                "Se connecter à ShowBook ?",
                "Continuer la connexion à ShowBook avec votre compte MyTV (user@example.com) ?"
            ),
            (
                "ar",
                "المتابعة باستخدام \u{2068}MyTV\u{2069}",
                "تسجيل الدخول إلى \u{2068}ShowBook\u{2069}؟",
                "هل تريد متابعة تسجيل الدخول إلى \u{2068}ShowBook\u{2069} باستخدام حسابك في "
                    + "\u{2068}MyTV\u{2069} (\u{2068}user@example.com\u{2069})؟"
            )
        ]

        for (localeId, expectedEntries) in expectations {
            let controller = LocalizationController(initialLocale: Locale(identifier: localeId))
            let common = CommonStrings(provider: controller)
            for (keyPath, (rawKey, expectedValue)) in expectedEntries {
                XCTAssertEqual(common[keyPath: keyPath], expectedValue)
                XCTAssertEqual(controller.string(rawKey), expectedValue)
                XCTAssertEqual(String(keyPath, in: common), expectedValue)
            }
        }

        for (localeId, expectedContinue, expectedTitle, expectedMessage) in formattedExpectations {
            let controller = LocalizationController(initialLocale: Locale(identifier: localeId))
            let common = CommonStrings(provider: controller)
            XCTAssertEqual(common.string(\.authSsoContinueWith, "MyTV"), expectedContinue)
            XCTAssertEqual(common.string(\.authSsoConfirmTitle, "ShowBook"), expectedTitle)
            XCTAssertEqual(
                common.string(\.authSsoConfirmMessage, "ShowBook", "MyTV", "user@example.com"),
                expectedMessage
            )
        }
    }
}
