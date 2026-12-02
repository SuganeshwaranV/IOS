import SwiftUI

struct LoginView: View {
    @Environment(AuthenticationViewModel.self) private var authentication
    @AppStorage(BiometricAuthenticationService.preferenceKey) private var biometricLoginEnabled = false
    @State private var username = ""
    @State private var password = ""
    @State private var isPasswordVisible = false
    @FocusState private var focusedField: LoginField?

    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                VStack(spacing: 22) {
                    VStack(spacing: 12) {
                        Image(systemName: "checklist")
                            .font(.system(size: 34, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(width: 76, height: 76)
                            .background(AppColors.accent.gradient, in: RoundedRectangle(cornerRadius: 22))
                            .accessibilityHidden(true)
                        Text(AppConfiguration.name)
                            .font(.title2.bold())
                        Text("Welcome back")
                            .font(.title3.weight(.semibold))
                        Text("Sign in to manage your classroom.")
                            .font(.subheadline)
                            .foregroundStyle(AppColors.secondaryText)
                    }
                    .multilineTextAlignment(.center)
                    .padding(.bottom, 4)

                    AppCard {
                        VStack(spacing: 14) {
                            TextField("Username", text: $username)
                                .textContentType(.username)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                                .focused($focusedField, equals: .username)
                                .loginField()
                                .accessibilityLabel("Educator username")
                                .submitLabel(.next)
                                .onSubmit { focusedField = .password }

                            HStack(spacing: 8) {
                                Group {
                                    if isPasswordVisible {
                                        TextField("Password", text: $password)
                                    } else {
                                        SecureField("Password", text: $password)
                                    }
                                }
                                .textContentType(.password)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                                .focused($focusedField, equals: .password)
                                .submitLabel(.go)
                                .onSubmit { submitLogin() }
                                .accessibilityLabel("Educator password")

                                Button {
                                    isPasswordVisible.toggle()
                                    focusedField = .password
                                } label: {
                                    Image(systemName: isPasswordVisible ? "eye.slash" : "eye")
                                        .foregroundStyle(AppColors.secondaryText)
                                }
                                .accessibilityLabel(isPasswordVisible ? "Hide password" : "Show password")
                            }
                            .loginField()

                            if let error = authentication.errorMessage {
                                Text(error)
                                    .font(.footnote)
                                    .foregroundStyle(AppColors.error)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .accessibilityLiveRegion(.assertive)
                            }

                            PrimaryButton(
                                title: authentication.isAuthenticating ? "Signing in…" : "Sign In",
                                symbol: "arrow.right",
                                isDisabled: authentication.isAuthenticating,
                                isLoading: authentication.isAuthenticating,
                                action: submitLogin
                            )
                        }
                    }

                    if biometricLoginEnabled && authentication.biometricAvailability.isAvailable {
                        BiometricLoginView(
                            availability: authentication.biometricAvailability,
                            isLoading: authentication.isAuthenticating,
                            action: {
                                focusedField = nil
                                Task { await authentication.loginWithBiometrics() }
                            }
                        )
                    }

                    Text("Prototype account: educator · classroom123")
                        .font(.caption)
                        .foregroundStyle(AppColors.secondaryText)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 28)
                .frame(maxWidth: 480)
                .frame(maxWidth: .infinity)
                .frame(minHeight: geometry.size.height, alignment: .center)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(AppColors.background.ignoresSafeArea())
        }
        .appScreenBackground()
        .onTapGesture { focusedField = nil }
    }

    private func submitLogin() {
        focusedField = nil
        Task { await authentication.login(username: username, password: password) }
    }

    private enum LoginField: Hashable {
        case username
        case password
    }
}

private extension View {
    func loginField() -> some View {
        padding(14)
            .background(AppColors.secondaryBackground, in: RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(AppColors.border, lineWidth: 1))
    }
}
