import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'login_page.dart';

class InventarioPagina extends StatefulWidget {
  const InventarioPagina({super.key});

  @override
  State<InventarioPagina> createState() => _InventarioPaginaState();
}

class _InventarioPaginaState extends State<InventarioPagina> {
  final _formKey = GlobalKey<FormState>();

  final _nomeController = TextEditingController();
  final _quantidadeController = TextEditingController();
  final _precoController = TextEditingController();

  List<Map<String, dynamic>> _produtos = [];

  bool _isLoading = false;

  final SupabaseClient _supabase = Supabase.instance.client;

  @override
  void initState() {
    super.initState();
    _carregarProdutos();
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _quantidadeController.dispose();
    _precoController.dispose();
    super.dispose();
  }

  Future<void> _carregarProdutos() async {
    setState(() => _isLoading = true);

    try {
      final response = await _supabase
          .from('produtos')
          .select()
          .order('created_at', ascending: false);

      setState(() {
        _produtos = List<Map<String, dynamic>>.from(response);
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);

      _mostrarMensagem(
        'Erro ao carregar produtos: $e',
        isErro: true,
      );
    }
  }

  Future<void> _salvarProduto() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final nome = _nomeController.text.trim();

      final quantidade =
          int.parse(_quantidadeController.text);

      final preco = double.parse(
        _precoController.text.replaceAll(',', '.'),
      );

      await _supabase.from('produtos').insert({
        'nome': nome,
        'quantidade': quantidade,
        'preco': preco,
      });

      _nomeController.clear();
      _quantidadeController.clear();
      _precoController.clear();

      await _carregarProdutos();

      _mostrarMensagem('Produto salvo com sucesso!');
    } catch (e) {
      setState(() => _isLoading = false);

      _mostrarMensagem(
        'Erro ao salvar produto: $e',
        isErro: true,
      );
    }
  }

  Future<void> _incrementarQuantidade(
    Map<String, dynamic> produto,
  ) async {
    try {
      final int id = produto['id'];

      final int quantidadeAtual =
          produto['quantidade'] ?? 0;

      final int novaQuantidade =
          quantidadeAtual + 1;

      await _supabase
          .from('produtos')
          .update({
            'quantidade': novaQuantidade,
          })
          .eq('id', id);

      await _carregarProdutos();

      _mostrarMensagem(
        'Quantidade incrementada para ${produto['nome']}!',
      );
    } catch (e) {
      _mostrarMensagem(
        'Erro ao incrementar quantidade: $e',
        isErro: true,
      );
    }
  }

  Future<void> _decrementarQuantidade(
    Map<String, dynamic> produto,
  ) async {
    try {
      final int id = produto['id'];

      final int quantidadeAtual =
          produto['quantidade'] ?? 0;

      if (quantidadeAtual <= 0) {
        _mostrarMensagem(
          'Não é possível diminuir! A quantidade já é 0.',
          isErro: true,
        );
        return;
      }

      final int novaQuantidade =
          quantidadeAtual - 1;

      await _supabase
          .from('produtos')
          .update({
            'quantidade': novaQuantidade,
          })
          .eq('id', id);

      await _carregarProdutos();

      _mostrarMensagem(
        'Quantidade diminuída para ${produto['nome']}!',
      );
    } catch (e) {
      _mostrarMensagem(
        'Erro ao diminuir quantidade: $e',
        isErro: true,
      );
    }
  }

  Future<void> _deletarProduto(
    Map<String, dynamic> produto,
  ) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar exclusão'),
        content: Text(
          'Deseja realmente excluir o produto "${produto['nome']}"?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context, false);
            },
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context, true);
            },
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      setState(() => _isLoading = true);

      try {
        await _supabase
            .from('produtos')
            .delete()
            .eq('id', produto['id']);

        await _carregarProdutos();

        _mostrarMensagem(
          'Produto excluído com sucesso!',
        );
      } catch (e) {
        setState(() => _isLoading = false);

        _mostrarMensagem(
          'Erro ao excluir produto: $e',
          isErro: true,
        );
      }
    }
  }

  // Função para fazer logout
  Future<void> _fazerLogout() async {
    try {
      await _supabase.auth.signOut();
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const LoginPage()),
        );
      }
    } catch (e) {
      _mostrarMensagem('Erro ao sair: $e', isErro: true);
    }
  }

  void _mostrarMensagem(
    String mensagem, {
    bool isErro = false,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensagem),
        backgroundColor:
            isErro ? Colors.red : Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sistema de Inventário'),
        backgroundColor: Colors.pink[100],
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _carregarProdutos,
            tooltip: 'Atualizar',
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _fazerLogout,
            tooltip: 'Sair',
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _nomeController,
                    decoration:
                        const InputDecoration(
                      labelText:
                          'Nome do Produto',
                      prefixIcon: Icon(
                        Icons.shopping_bag,
                      ),
                      border:
                          OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null ||
                          value.trim().isEmpty) {
                        return 'Por favor, insira o nome do produto';
                      }

                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller:
                              _quantidadeController,
                          decoration:
                              const InputDecoration(
                            labelText:
                                'Quantidade',
                            prefixIcon: Icon(
                              Icons.numbers,
                            ),
                            border:
                                OutlineInputBorder(),
                          ),
                          keyboardType:
                              TextInputType
                                  .number,
                          validator: (value) {
                            if (value == null ||
                                value.isEmpty) {
                              return 'Insira a quantidade';
                            }

                            if (int.tryParse(
                                    value) ==
                                null) {
                              return 'Digite um número válido';
                            }

                            if (int.parse(
                                    value) <
                                0) {
                              return 'A quantidade não pode ser negativa';
                            }

                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller:
                              _precoController,
                          decoration:
                              const InputDecoration(
                            labelText:
                                'Preço (R\$)',
                            prefixIcon: Icon(
                              Icons.attach_money,
                            ),
                            border:
                                OutlineInputBorder(),
                          ),
                          keyboardType:
                              const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          validator: (value) {
                            if (value == null ||
                                value.isEmpty) {
                              return 'Insira o preço';
                            }

                            final preco =
                                double.tryParse(
                              value.replaceAll(
                                  ',', '.'),
                            );

                            if (preco ==
                                null) {
                              return 'Digite um preço válido';
                            }

                            if (preco < 0) {
                              return 'O preço não pode ser negativo';
                            }

                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child:
                        ElevatedButton.icon(
                      onPressed: _isLoading
                          ? null
                          : _salvarProduto,
                      icon: const Icon(
                        Icons.save,
                      ),
                      label: const Text(
                        'Salvar Produto',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child:
                _isLoading &&
                        _produtos.isEmpty
                    ? const Center(
                        child:
                            CircularProgressIndicator(),
                      )
                    : RefreshIndicator(
                        onRefresh:
                            _carregarProdutos,
                        child:
                            _produtos.isEmpty
                                ? const Center(
                                    child: Text(
                                      'Nenhum produto cadastrado',
                                    ),
                                  )
                                : ListView.builder(
                                    padding:
                                        const EdgeInsets.all(
                                      16,
                                    ),
                                    itemCount:
                                        _produtos
                                            .length,
                                    itemBuilder:
                                        (
                                          context,
                                          index,
                                        ) {
                                      final produto =
                                          _produtos[index];

                                      final nome =
                                          produto[
                                                  'nome'] ??
                                              'Sem nome';

                                      final quantidade =
                                          produto[
                                                  'quantidade'] ??
                                              0;

                                      final preco =
                                          (produto['preco'] ??
                                                  0.0)
                                              .toDouble();

                                      // Lógica de cor do preço
                                      final corPreco = preco > 100 
                                          ? Colors.green 
                                          : Colors.red;

                                      return Card(
                                        margin:
                                            const EdgeInsets.only(
                                          bottom:
                                              12,
                                        ),
                                        child:
                                            ListTile(
                                          leading:
                                              CircleAvatar(
                                            backgroundColor: Colors.pink[100],
                                            child:
                                                Text(
                                              quantidade
                                                  .toString(),
                                            ),
                                          ),
                                          title:
                                              Text(
                                            nome,
                                          ),
                                          subtitle:
                                              Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment
                                                    .start,
                                            children: [
                                              Text(
                                                'Quantidade: $quantidade',
                                              ),
                                              Text(
                                                'R\$ ${preco.toStringAsFixed(2)}',
                                                style: TextStyle(
                                                  color: corPreco,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ],
                                          ),
                                          trailing:
                                              Row(
                                            mainAxisSize:
                                                MainAxisSize
                                                    .min,
                                            children: [
                                              // Botão DIMINUIR
                                              IconButton(
                                                icon:
                                                    const Icon(
                                                  Icons.remove_circle_outline,
                                                ),
                                                color:
                                                    Colors.orange,
                                                onPressed:
                                                    () =>
                                                        _decrementarQuantidade(
                                                  produto,
                                                ),
                                              ),
                                              // Botão AUMENTAR
                                              IconButton(
                                                icon:
                                                    const Icon(
                                                  Icons.add_circle_outline,
                                                ),
                                                color:
                                                    Colors.green,
                                                onPressed:
                                                    () =>
                                                        _incrementarQuantidade(
                                                  produto,
                                                ),
                                              ),
                                              // Botão DELETAR
                                              IconButton(
                                                icon:
                                                    const Icon(
                                                  Icons.delete_outline,
                                                ),
                                                color:
                                                    Colors.red,
                                                onPressed:
                                                    () =>
                                                        _deletarProduto(
                                                  produto,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                      ),
          ),
        ],
      ),
    );
  }
}