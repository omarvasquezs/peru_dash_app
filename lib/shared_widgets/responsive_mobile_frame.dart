import 'package:flutter/material.dart';

/// Envuelve la aplicación en un marco con aspecto de smartphone cuando
/// se visualiza en pantallas grandes (Chrome, Edge, Windows Desktop).
/// En dispositivos móviles reales (pantallas < 480px) se expande al 100% automáticamente.
class ResponsiveMobileFrame extends StatelessWidget {
  final Widget child;

  const ResponsiveMobileFrame({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return LayoutBuilder(
      builder: (context, constraints) {
        // Si ya estamos en un móvil (ancho <= 480), mostrar a pantalla completa
        if (constraints.maxWidth <= 480) {
          return child;
        }

        // Si estamos en Chrome, Web o Desktop, simular teléfono inteligente
        return Scaffold(
          backgroundColor: isDark ? const Color(0xFF090D16) : const Color(0xFFE2E8F0),
          body: Center(
            child: Container(
              width: 420,
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF131924) : Colors.white,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: isDark ? Colors.white.withValues(alpha: 0.15) : const Color(0xFFCBD5E1),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.6 : 0.12),
                    blurRadius: 35,
                    spreadRadius: 8,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(26),
                child: Column(
                  children: [
                    // Barra superior estilo smartphone (Notch / Bocina)
                    Container(
                      height: 22,
                      color: isDark ? const Color(0xFF131924) : Colors.white,
                      child: Center(
                        child: Container(
                          width: 80,
                          height: 4,
                          decoration: BoxDecoration(
                            color: isDark ? Colors.white24 : Colors.black12,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    ),
                    Expanded(child: child),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
