import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../bloc/google_signin_bloc.dart';
import '../pages/google_signin_profile_page.dart';

/// Widget reutilizável para botão de Google Sign-In
class GoogleSignInButton extends StatelessWidget {
  final VoidCallback? onSuccess;
  final VoidCallback? onError;
  final String? customLabel;
  final bool isLoading;

  const GoogleSignInButton({
    Key? key,
    this.onSuccess,
    this.onError,
    this.customLabel,
    this.isLoading = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocListener<GoogleSignInBloc, GoogleSignInState>(
      listener: (context, state) {
        if (state is GoogleSignInSuccess) {
          onSuccess?.call();
          // Navega para a página de perfil
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => GoogleSignInProfilePage(
                userId: state.userId,
              ),
            ),
          );
        }
        if (state is GoogleSignInError) {
          onError?.call();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      child: SizedBox(
        width: double.infinity,
        height: 56,
        child: ElevatedButton.icon(
          onPressed: isLoading
              ? null
              : () {
                  context
                      .read<GoogleSignInBloc>()
                      .add(const GoogleSignInRequested());
                },
          icon: isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : SvgPicture.string(
                  _googleLogoSvg,
                  width: 20,
                  height: 20,
                ),
          label: Text(
            customLabel ?? 'Continuar com Google',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1F2937),
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: Colors.black,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(
                color: Color(0xFFD1D5DB),
                width: 1,
              ),
            ),
            shadowColor: Colors.transparent,
            elevation: 1,
          ),
        ),
      ),
    );
  }

  // SVG do logo do Google
  static const String _googleLogoSvg = '''<svg viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg">
    <circle cx="12" cy="12" r="10" fill="#F3F3F3"/>
    <path d="M 19.6 10.23h-7.07v2.62h4.12c-.26 1.37-1.04 2.53-2.21 3.31v2.77h3.57c2.08-1.92 3.28-4.74 3.28-8.07 0-.78-.07-1.53-.20-2.25z" fill="#4285F4"/>
    <path d="M 12.53 17.72c-.67.51-1.57.89-2.53.89-1.96 0-3.62-1.33-4.2-3.12H2.18v2.84C3.99 20.53 7.7 23 12 23c2.7 0 4.96-.89 6.62-2.42l-3.09-2.39z" fill="#34A853"/>
    <path d="M 5.95 14.5c-.15-.51-.23-1.05-.23-1.62s.08-1.11.23-1.62V8.04H2.18C1.43 9.55 1 11.22 1 13s.43 3.45 1.18 4.96l2.85-2.22.02-.24z" fill="#FBBC05"/>
    <path d="M 12 5.38c1.62 0 3.06.56 4.21 1.64l3.15-3.15C16.96 2.08 14.7 1 12 1 7.7 1 3.99 3.47 2.18 7.07l3.77 2.92c.58-1.79 2.24-3.12 4.2-3.12z" fill="#EA4335"/>
  </svg>''';
}

/// Dialog para login com Google
class GoogleSignInDialog extends StatelessWidget {
  final String title;
  final String description;

  const GoogleSignInDialog({
    Key? key,
    this.title = 'Fazer Login',
    this.description = 'Use sua conta Google para acessar a plataforma',
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: Colors.blue[100],
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.security,
                size: 32,
                color: Colors.blue[600],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              description,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 24),
            GoogleSignInButton(
              onSuccess: () {
                Navigator.of(context).pop(true);
              },
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancelar'),
            ),
          ],
        ),
      ),
    );
  }
}
