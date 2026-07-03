import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'menu_qr_scanner_screen.dart';

class QRCodeScreen extends StatefulWidget {
  final Map<String, dynamic> restaurant;

  const QRCodeScreen({super.key, required this.restaurant});

  @override
  State<QRCodeScreen> createState() => _QRCodeScreenState();
}

class _QRCodeScreenState extends State<QRCodeScreen> {
  String _qrCodeType = 'menu';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFED7F10),
        elevation: 0,
        title: const Text(
          'QR Code Menu',
          style: TextStyle(
              color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 24),
              _buildQRTypeSelector(),
              const SizedBox(height: 24),
              _buildQRCodeDisplay(),
              const SizedBox(height: 24),
              _buildPreviewButton(),
              const SizedBox(height: 24),
              _buildInstructions(),
              const SizedBox(height: 24),
              _buildActionButtons(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFED7F10), Color(0xFFC6690D)],
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.qr_code_2, color: Colors.white, size: 48),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.restaurant['name'],
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Menu Digital QR Code',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQRTypeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Type de QR Code',
          style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF333333)),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildQRTypeOption(
                'Menu Complet',
                'menu',
                Icons.restaurant_menu,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildQRTypeOption(
                'Informations',
                'info',
                Icons.info,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQRTypeOption(String label, String type, IconData icon) {
    final isSelected = _qrCodeType == type;

    return InkWell(
      onTap: () => setState(() => _qrCodeType = type),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFED7F10) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? const Color(0xFFED7F10) : Colors.grey.shade300,
            width: 2,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.white : const Color(0xFFED7F10),
              size: 32,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : const Color(0xFF333333),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQRCodeDisplay() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300, width: 2),
            ),
            child: Column(
              children: [
                // QR Code (simulé avec une image)
                Image.network(
                  'https://api.qrserver.com/v1/create-qr-code/?size=250x250&data=${_getQRData()}',
                  width: 250,
                  height: 250,
                  errorBuilder: (_, __, ___) => Container(
                    width: 250,
                    height: 250,
                    color: Colors.grey.shade200,
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.qr_code_2,
                            size: 100, color: Color(0xFFED7F10)),
                        SizedBox(height: 8),
                        Text('QR Code Menu',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFED7F10).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Scannez pour voir le ${_qrCodeType == 'menu' ? 'menu' : 'les infos'}',
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFED7F10)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            widget.restaurant['name'],
            style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF333333)),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            widget.restaurant['address'],
            style: const TextStyle(fontSize: 12, color: Color(0xFF666666)),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: _previewQRCode,
        icon: const Icon(Icons.preview),
        label: const Text('Prévisualiser le QR Code'),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFED7F10),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  Widget _buildInstructions() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF9E6),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFFC107)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.lightbulb, color: Color(0xFFFFC107)),
              const SizedBox(width: 12),
              const Text(
                'Comment utiliser votre QR Code',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF333333)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildInstructionItem('1', 'Téléchargez et imprimez le QR Code'),
          _buildInstructionItem(
              '2', 'Placez-le sur les tables de votre restaurant'),
          _buildInstructionItem('3', 'Les clients scannent pour voir le menu'),
          _buildInstructionItem(
              '4', 'Mise à jour automatique du menu en temps réel'),
        ],
      ),
    );
  }

  Widget _buildInstructionItem(String number, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: const BoxDecoration(
              color: Color(0xFFED7F10),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                number,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 14, color: Color(0xFF333333)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _downloadQRCode,
            icon: const Icon(Icons.download),
            label: const Text('Télécharger le QR Code'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFED7F10),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _shareQRCode,
            icon: const Icon(Icons.share),
            label: const Text('Partager le QR Code'),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFFED7F10),
              side: const BorderSide(color: Color(0xFFED7F10)),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _printQRCode,
            icon: const Icon(Icons.print),
            label: const Text('Imprimer le QR Code'),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF2196F3),
              side: const BorderSide(color: Color(0xFF2196F3)),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ),
      ],
    );
  }

  String _getQRData() {
    if (_qrCodeType == 'menu') {
      return 'https://fasofood.bf/menu/${widget.restaurant['name'].toLowerCase().replaceAll(' ', '-')}';
    } else {
      return 'https://fasofood.bf/restaurant/${widget.restaurant['name'].toLowerCase().replaceAll(' ', '-')}';
    }
  }

  void _previewQRCode() {
    final restaurantId = widget.restaurant['id'] ?? '';
    final restaurantName = widget.restaurant['name'] ?? 'Restaurant';

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MenuQRScannerScreen(
          restaurantId: restaurantId,
          restaurantName: restaurantName,
        ),
      ),
    );
  }

  void _downloadQRCode() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('QR Code téléchargé avec succès'),
        backgroundColor: Color(0xFF4CAF50),
      ),
    );
  }

  void _shareQRCode() {
    Clipboard.setData(ClipboardData(text: _getQRData()));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Lien copié dans le presse-papiers'),
        backgroundColor: Color(0xFF4CAF50),
      ),
    );
  }

  void _printQRCode() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.print, color: Color(0xFFED7F10)),
            SizedBox(width: 12),
            Text('Imprimer le QR Code'),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Options d\'impression recommandées:'),
            SizedBox(height: 12),
            Text('• Format: A4'),
            Text('• Qualité: Haute'),
            Text('• Taille du QR: 10x10 cm minimum'),
            SizedBox(height: 12),
            Text('Le QR Code sera envoyé à votre imprimante par défaut.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Impression lancée...'),
                  backgroundColor: Color(0xFF4CAF50),
                ),
              );
            },
            icon: const Icon(Icons.print),
            label: const Text('Imprimer'),
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFED7F10)),
          ),
        ],
      ),
    );
  }
}
