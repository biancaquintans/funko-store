class UserAccount {
  final String nome;
  final String email;
  final String senhaHash;
  final bool isAdmin;

  const UserAccount({
    required this.nome,
    required this.email,
    required this.senhaHash,
    this.isAdmin = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'nome': nome,
      'email': email,
      'senhaHash': senhaHash,
      'isAdmin': isAdmin,
    };
  }

  factory UserAccount.fromMap(Map<String, dynamic> map) {
    return UserAccount(
      nome: map['nome']?.toString() ?? '',
      email: map['email']?.toString() ?? '',
      senhaHash: map['senhaHash']?.toString() ?? '',
      isAdmin: map['isAdmin'] == true,
    );
  }
}
