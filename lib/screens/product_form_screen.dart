import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/funko_product.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/product_image.dart';

/// Formulário para cadastrar ou editar um produto (painel do lojista).
class ProductFormScreen extends StatefulWidget {
  final FunkoProduct? produto; // null = novo produto

  const ProductFormScreen({super.key, this.produto});

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomeController = TextEditingController();
  final _personagemController = TextEditingController();
  final _edicaoController = TextEditingController();
  final _precoController = TextEditingController();
  final _quantidadeController = TextEditingController();
  final _descricaoController = TextEditingController();
  final _urlController = TextEditingController();

  final StorageService _storage = StorageService();
  final ImagePicker _imagePicker = ImagePicker();

  String? _imagemBase64;
  bool _salvando = false;

  bool get _editando => widget.produto != null;

  @override
  void initState() {
    super.initState();
    final p = widget.produto;
    if (p != null) {
      _nomeController.text = p.nomeProduto;
      _personagemController.text = p.personagem;
      _edicaoController.text = p.edicao;
      _precoController.text = p.preco.toStringAsFixed(2).replaceAll('.', ',');
      _quantidadeController.text = p.quantidade.toString();
      _descricaoController.text = p.descricao;
      _imagemBase64 = p.imagemBase64;
      _urlController.text = p.imagemUrl ?? '';
    }
    _urlController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _personagemController.dispose();
    _edicaoController.dispose();
    _precoController.dispose();
    _quantidadeController.dispose();
    _descricaoController.dispose();
    _urlController.dispose();
    super.dispose();
  }

  void _mostrarMensagem(String mensagem) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensagem)),
    );
  }

  Future<void> _selecionarImagem() async {
    try {
      final XFile? imagem = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 600,
        maxHeight: 600,
        imageQuality: 70,
      );
      if (imagem == null) return;

      final bytes = await imagem.readAsBytes();
      if (!mounted) return;
      setState(() => _imagemBase64 = base64Encode(bytes));
    } catch (erro) {
      if (!mounted) return;
      _mostrarMensagem('Erro ao selecionar imagem: ${mensagemErro(erro)}');
    }
  }

  Future<void> _salvar() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final preco = double.parse(_precoController.text.trim().replaceAll(',', '.'));
    final quantidade = int.parse(_quantidadeController.text.trim());

    final produto = FunkoProduct(
      id: widget.produto?.id ?? FunkoProduct.novoId(),
      nomeProduto: _nomeController.text.trim(),
      personagem: _personagemController.text.trim(),
      edicao: _edicaoController.text.trim(),
      preco: preco,
      quantidade: quantidade,
      descricao: _descricaoController.text.trim(),
      imagemBase64: _imagemBase64,
      imagemUrl: _urlController.text.trim().isEmpty
          ? null
          : _urlController.text.trim(),
      imagemArquivo: widget.produto?.imagemArquivo,
    );

    setState(() => _salvando = true);
    try {
      if (_editando) {
        await _storage.updateProduct(produto);
      } else {
        await _storage.addProduct(produto);
      }
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (erro) {
      if (!mounted) return;
      _mostrarMensagem('Erro ao salvar produto: ${mensagemErro(erro)}');
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  Widget _campo({
    required String label,
    required TextEditingController controller,
    required String? Function(String?) validator,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? hint,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_editando ? 'Editar produto' : 'Novo produto'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.only(bottom: 22),
                decoration: BoxDecoration(
                  color: AppColors.branco,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.borda),
                ),
                child: Column(
                  children: [
                    const Text(
                      'Foto do Funko Pop',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.preto,
                      ),
                    ),
                    const SizedBox(height: 14),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: ProductImage(
                        base64: _imagemBase64,
                        url: _urlController.text,
                        arquivo: widget.produto?.imagemArquivo,
                        rotulo: _personagemController.text,
                        semente: _nomeController.text,
                        width: 190,
                        height: 190,
                        fit: BoxFit.contain,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        ElevatedButton.icon(
                          onPressed: _selecionarImagem,
                          icon: const Icon(Icons.image),
                          label: Text(
                            _imagemBase64 == null
                                ? 'Selecionar foto'
                                : 'Trocar foto',
                          ),
                        ),
                        if (_imagemBase64 != null)
                          OutlinedButton.icon(
                            onPressed: () {
                              setState(() => _imagemBase64 = null);
                            },
                            icon: const Icon(Icons.delete_outline),
                            label: const Text('Remover foto'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _urlController,
                      keyboardType: TextInputType.url,
                      decoration: const InputDecoration(
                        labelText: 'Ou cole o link (URL) de uma foto',
                        hintText: 'https://...',
                        prefixIcon: Icon(Icons.link),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Dica: links ocupam menos espaço que fotos enviadas. '
                      'Se houver foto enviada, ela tem prioridade.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textoSecundario,
                      ),
                    ),
                  ],
                ),
              ),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    _campo(
                      label: 'Nome do produto *',
                      controller: _nomeController,
                      hint: 'Ex.: Funko Pop Homem-Aranha',
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Informe o nome do produto.'
                          : null,
                    ),
                    _campo(
                      label: 'Personagem ou franquia *',
                      controller: _personagemController,
                      hint: 'Ex.: Marvel',
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Informe o personagem ou a franquia.'
                          : null,
                    ),
                    _campo(
                      label: 'Edição ou número',
                      controller: _edicaoController,
                      validator: (v) => null,
                    ),
                    _campo(
                      label: 'Preço (R\$) *',
                      controller: _precoController,
                      hint: 'Ex.: 149,90',
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Informe o preço.';
                        }
                        final preco =
                            double.tryParse(v.trim().replaceAll(',', '.'));
                        if (preco == null || !preco.isFinite || preco <= 0) {
                          return 'Digite um preço válido.';
                        }
                        return null;
                      },
                    ),
                    _campo(
                      label: 'Quantidade em estoque *',
                      controller: _quantidadeController,
                      hint: 'Ex.: 10',
                      keyboardType: TextInputType.number,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Informe a quantidade.';
                        }
                        final qtd = int.tryParse(v.trim());
                        if (qtd == null || qtd < 0) {
                          return 'Digite uma quantidade válida.';
                        }
                        return null;
                      },
                    ),
                    _campo(
                      label: 'Descrição do produto',
                      controller: _descricaoController,
                      maxLines: 3,
                      validator: (v) => null,
                    ),
                  ],
                ),
              ),
              ElevatedButton.icon(
                onPressed: _salvando ? null : _salvar,
                icon: Icon(_editando ? Icons.save : Icons.add),
                label: Text(
                  _salvando
                      ? 'Salvando...'
                      : _editando
                          ? 'Salvar alterações'
                          : 'Cadastrar produto',
                ),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
