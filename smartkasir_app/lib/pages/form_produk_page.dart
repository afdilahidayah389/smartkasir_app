import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../models/product.dart';
import '../helpers/database_helper.dart';

class FormProdukPage extends StatefulWidget {
  final Product? produk;
  const FormProdukPage({super.key, this.produk});

  @override
  State<FormProdukPage> createState() => _FormProdukPageState();
}

class _FormProdukPageState extends State<FormProdukPage> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _hargaController = TextEditingController();
  final _stokController = TextEditingController();
  
  String _kategoriTerpilih = 'Makanan';
  final List<String> _kategoriList = ['Makanan', 'Minuman', 'Snack', 'Dessert'];
  bool _sedangMenyimpan = false;

  bool get _isEditMode => widget.produk != null;

  @override
  void initState() {
    super.initState();
    if (_isEditMode) {
      final p = widget.produk!;
      _namaController.text = p.name;
      _hargaController.text = p.price.toInt().toString();
      _stokController.text = p.stock.toString();
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _hargaController.dispose();
    _stokController.dispose();
    super.dispose();
  }

  void _simpanKeDatabase() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _sedangMenyimpan = true);

    try {
      final price = double.parse(_hargaController.text.trim());
      final stock = int.parse(_stokController.text.trim());

      final produkData = Product(
        id: _isEditMode ? widget.produk!.id : null,
        name: _namaController.text.trim(),
        price: price,
        stock: stock,
      );

      if (_isEditMode) {
        await DatabaseHelper.instance.updateProduct(produkData);
      } else {
        await DatabaseHelper.instance.insertProduct(produkData);
      }

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _sedangMenyimpan = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? 'Edit Produk' : 'Tambah Produk Baru'),
        backgroundColor: const Color(0xFF1E3A8A),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _namaController,
                decoration: const InputDecoration(labelText: 'Nama Produk Barang'),
                validator: (val) => val == null || val.trim().isEmpty ? 'Nama wajib diisi' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _kategoriTerpilih,
                decoration: const InputDecoration(labelText: 'Kategori'),
                items: _kategoriList.map((kat) {
                  return DropdownMenuItem(value: kat, child: Text(kat));
                }).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _kategoriTerpilih = val);
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _hargaController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(labelText: 'Harga Jual (Rp)'),
                validator: (val) => val == null || val.isEmpty ? 'Harga wajib diisi' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _stokController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(labelText: 'Stok Fisik'),
                validator: (val) => val == null || val.isEmpty ? 'Stok wajib diisi' : null,
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1E3A8A),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: _sedangMenyimpan ? null : _simpanKeDatabase,
                  child: Text(_isEditMode ? 'PERBARUI DATA' : 'SIMPAN PRODUK'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}