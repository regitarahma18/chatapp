import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class FontSizes {
  static const small = 12.0;
  static const standart = 14.0;
  static const standartUp = 16.0;
  static const medium = 20.0;
  static const large = 28.0;
}

class DefaultColors{
  static const Color darkText = Color(0xFF2E402E);
  static const Color greyText = Color(0xFF9aaf8f);
  static const Color whiteText = Color(0xFFFFFFFF);

  // Warna hijau baru yang lebih tua dan lembut
  static const Color senderMessage = Color(0xFFC1DBB3);
  static const Color receiverMessage = Color(0xFFFFFFFF);

  static const Color sentMessageInput = Color(0xFFFFFFFF);
  static const Color messageListPage = Color(0xFFF0F4F0);
  // Warna tombol disamakan agar konsisten
  static const Color buttonColor = Color(0xFF97c27f);
}

class AppTheme{
  static ThemeData get darkTheme{
    return ThemeData(
        brightness: Brightness.light,

        primaryColor: DefaultColors.buttonColor,
        scaffoldBackgroundColor: DefaultColors.messageListPage,

        iconTheme: const IconThemeData(
            color: DefaultColors.darkText
        ),

        appBarTheme: AppBarTheme(
          backgroundColor: DefaultColors.messageListPage,
          elevation: 0,
          iconTheme: const IconThemeData(color: DefaultColors.darkText),
          titleTextStyle: GoogleFonts.poppins(
            color: DefaultColors.darkText,
            fontSize: FontSizes.medium,
            fontWeight: FontWeight.bold,
          ),
        ),

        tabBarTheme: const TabBarThemeData(
          labelColor: DefaultColors.darkText,
          unselectedLabelColor: DefaultColors.greyText,
          indicatorColor: DefaultColors.darkText,
        ),

        textTheme: TextTheme(
          titleMedium: GoogleFonts.poppins(
            fontSize: FontSizes.medium,
            color: DefaultColors.darkText,
          ),
          titleLarge: GoogleFonts.poppins(
            fontSize: FontSizes.large,
            color: DefaultColors.darkText,
          ),
          bodySmall: GoogleFonts.poppins(
            fontSize: FontSizes.standartUp,
            color: DefaultColors.darkText,
          ),
          bodyMedium: GoogleFonts.poppins(
            fontSize: FontSizes.standart,
            color: DefaultColors.darkText,
          ),
          bodyLarge: GoogleFonts.poppins(
            fontSize: FontSizes.standartUp,
            color: DefaultColors.darkText,
          ),
        ),

        textButtonTheme: TextButtonThemeData(
            style: TextButton.styleFrom(
              foregroundColor: DefaultColors.darkText,
            )
        ),

        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
              backgroundColor: DefaultColors.buttonColor,
              foregroundColor: DefaultColors.whiteText
          ),
        ),

        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: DefaultColors.sentMessageInput,
          hintStyle: GoogleFonts.poppins(
            fontSize: FontSizes.standart,
            color: DefaultColors.greyText,
          ),
          labelStyle: GoogleFonts.poppins(
              color: DefaultColors.darkText
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: DefaultColors.buttonColor, width: 2),
          ),
        )
    );
  }
}