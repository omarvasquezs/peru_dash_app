import 'package:flutter/material.dart';

/// Marco responsivo que se autoajusta fluidamente a cualquier navegador y tamaño de pantalla
/// (Chrome, Edge, Firefox, Safari, Móvil, Tablet, Laptop y Desktop).
/// Elimina marcos artificiales de celular, notches y bordes recortados.
class ResponsiveMobileFrame extends StatelessWidget {
  final Widget child;

  const ResponsiveMobileFrame({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // En cualquier pantalla de móvil o tablet (ancho <= 768px), 100% fluido a pantalla completa
        if (constraints.maxWidth <= 768) {
          return child;
        }

        // En pantallas de escritorio / monitores anchos (ancho > 768px):
        // Se autoajusta ocupando toda la altura y ancho del navegador,
        // con fondo continuo sin bordes ni muescas de teléfono, y centrado armónico para máxima legibilidad.
        final bg = Theme.of(context).scaffoldBackgroundColor;

        return Scaffold(
          backgroundColor: bg,
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: child,
            ),
          ),
        );
      },
    );
  }
}
