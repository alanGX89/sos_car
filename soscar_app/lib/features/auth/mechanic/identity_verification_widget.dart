import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../core/theme/app_colors.dart';

class IdentityVerificationWidget extends StatefulWidget {
  final VoidCallback onVerificationSuccess;

  const IdentityVerificationWidget({super.key, required this.onVerificationSuccess});

  @override
  State<IdentityVerificationWidget> createState() => _IdentityVerificationWidgetState();
}

class _IdentityVerificationWidgetState extends State<IdentityVerificationWidget> {
  final _picker = ImagePicker();
  
  File? _ciImage;
  File? _faceImage;
  
  bool _isCiValid = false;
  bool _isFaceValid = false;
  
  bool _isProcessingCi = false;
  bool _isProcessingFace = false;

  String _ciError = '';
  String _faceError = '';

  Future<void> _takeCiPhoto() async {
    final XFile? photo = await _picker.pickImage(source: ImageSource.camera);
    if (photo == null) return;
    
    setState(() {
      _ciImage = File(photo.path);
      _isProcessingCi = true;
      _ciError = '';
    });

    try {
      final inputImage = InputImage.fromFilePath(photo.path);
      final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
      final RecognizedText recognizedText = await textRecognizer.processImage(inputImage);
      textRecognizer.close();

      String fullText = recognizedText.text.replaceAll('\n', ' ');
      
      // CI Regex: 7 or 8 digits, optionally followed by extension (e.g. SC, LP, CB) or alphanumeric string
      // Ejemplos: 1234567, 12345678, 1234567-1B, 1234567 SC
      final ciRegex = RegExp(r'\b\d{7,8}\b', caseSensitive: false);
      
      bool foundBolivianCIParameters = ciRegex.hasMatch(fullText) || fullText.toUpperCase().contains('BOLIVIA') || fullText.toUpperCase().contains('IDENTIDAD');

      setState(() {
        _isCiValid = foundBolivianCIParameters;
        if (!_isCiValid) {
          _ciError = 'No se detectó un CI válido. Asegúrate de mostrar la parte frontal.';
        }
      });
    } catch (e) {
      setState(() { _ciError = 'Error procesando imagen del carnet.'; });
    } finally {
      setState(() => _isProcessingCi = false);
    }
  }

  Future<void> _takeSelfie() async {
    final XFile? photo = await _picker.pickImage(
      source: ImageSource.camera,
      preferredCameraDevice: CameraDevice.front,
    );
    if (photo == null) return;

    setState(() {
      _faceImage = File(photo.path);
      _isProcessingFace = true;
      _faceError = '';
    });

    try {
      final inputImage = InputImage.fromFilePath(photo.path);
      final options = FaceDetectorOptions(
        enableContours: false,
        enableClassification: true,
      );
      final faceDetector = FaceDetector(options: options);
      final List<Face> faces = await faceDetector.processImage(inputImage);
      faceDetector.close();

      setState(() {
        _isFaceValid = faces.isNotEmpty;
        if (!_isFaceValid) {
          _faceError = 'No se detectó un rostro claro.';
        }
      });
    } catch (e) {
      setState(() { _faceError = 'Error analizando la fotografía.'; });
    } finally {
      setState(() => _isProcessingFace = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // CI Section
        Text('Paso 4: Verificación de Identidad', style: TextStyle(fontFamily: 'Poppins', fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.charcoal)),
        const SizedBox(height: 8),
        Text('Requerimos tecnología OCR y Machine Learning para validar que eres un profesional de confianza.', style: TextStyle(fontFamily: 'Poppins', fontSize: 13, color: AppColors.darkGray)),
        const SizedBox(height: 24),

        _buildCaptureCard(
          title: 'Carnet de Identidad (CI)',
          description: 'Bolivia - Parte frontal',
          icon: FontAwesomeIcons.idCard,
          image: _ciImage,
          isValid: _isCiValid,
          isProcessing: _isProcessingCi,
          error: _ciError,
          onTap: _takeCiPhoto,
        ),
        
        const SizedBox(height: 16),
        
        _buildCaptureCard(
          title: 'Fotografía Facial',
          description: 'Tómate una selfie para la validación biométrica.',
          icon: FontAwesomeIcons.cameraRetro,
          image: _faceImage,
          isValid: _isFaceValid,
          isProcessing: _isProcessingFace,
          error: _faceError,
          onTap: _takeSelfie,
        ),

        const SizedBox(height: 32),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: (_isCiValid && _isFaceValid) ? widget.onVerificationSuccess : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.greenPrimary,
              disabledBackgroundColor: AppColors.lightGray,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Completar Solicitud', style: TextStyle(fontFamily: 'Poppins', fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.white)),
          ),
        ),
      ],
    );
  }

  Widget _buildCaptureCard({
    required String title,
    required String description,
    required IconData icon,
    required File? image,
    required bool isValid,
    required bool isProcessing,
    required String error,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          border: Border.all(color: isValid ? AppColors.greenPrimary : AppColors.lightGray, width: 2),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: AppColors.charcoal.withOpacity(0.05), blurRadius: 10)],
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: isValid ? AppColors.greenPrimary.withOpacity(0.1) : AppColors.offWhite,
                borderRadius: BorderRadius.circular(12),
              ),
              child: isProcessing 
                 ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
                 : (image != null 
                     ? ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.file(image, fit: BoxFit.cover))
                     : Center(child: Icon(icon, color: AppColors.greenPrimary))
                   ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontFamily: 'Poppins', fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.charcoal)),
                  Text(error.isNotEmpty ? error : description, style: TextStyle(fontFamily: 'Poppins', fontSize: 12, color: error.isNotEmpty ? AppColors.emergency : AppColors.darkGray)),
                ],
              ),
            ),
            if (isValid) const Icon(FontAwesomeIcons.circleCheck, color: AppColors.greenPrimary, size: 24),
          ],
        ),
      ),
    );
  }
}
