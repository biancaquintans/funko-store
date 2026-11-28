import '../models/funko_product.dart';

/// Aumente este número sempre que acrescentar Funkos novos à lista.
/// Assim o app cadastra os novos no banco na próxima vez que abrir,
/// sem apagar nem duplicar os que já existem.
const int versaoCatalogo = 2;

/// Produtos cadastrados automaticamente na primeira vez que o banco é criado.
///
/// FOTOS: o último campo de cada produto é o nome do arquivo da foto.
/// Salve a foto em  assets/funkos/<nome>.png  (ou .jpg) e ela aparece sozinha.
/// Ex.: assets/funkos/homem-aranha.png
List<FunkoProduct> catalogoInicial() {
  FunkoProduct criar(
    String arquivo,
    String nome,
    String franquia,
    String edicao,
    double preco,
    int estoque,
    String descricao,
  ) {
    return FunkoProduct(
      id: 'fk-$arquivo',
      nomeProduto: nome,
      personagem: franquia,
      edicao: edicao,
      preco: preco,
      quantidade: estoque,
      descricao: descricao,
      imagemArquivo: arquivo,
    );
  }

  return [
    // Marvel
    criar('homem-aranha', 'Funko Pop Homem-Aranha', 'Marvel', 'Edição padrão',
        119.90, 12, 'O amigão da vizinhança em vinil, com o uniforme clássico.'),
    criar('homem-de-ferro', 'Funko Pop Homem de Ferro', 'Marvel',
        'Edição padrão', 129.90, 9,
        'Tony Stark com a armadura vermelha e dourada.'),
    criar('capitao-america', 'Funko Pop Capitão América', 'Marvel',
        'Edição padrão', 124.90, 7, 'Steve Rogers com o escudo de vibranium.'),
    criar('thor', 'Funko Pop Thor', 'Marvel', 'Edição padrão', 124.90, 6,
        'O Deus do Trovão segurando o Mjolnir.'),
    criar('groot', 'Funko Pop Groot', 'Marvel', 'Edição padrão', 99.90, 14,
        'Groot, dos Guardiões da Galáxia, em versão fofa.'),
    criar('wolverine', 'Funko Pop Wolverine', 'Marvel', 'Edição padrão',
        134.90, 4, 'Logan com as garras de adamantium à mostra.'),

    // DC Comics
    criar('batman', 'Funko Pop Batman', 'DC Comics', 'Edição padrão', 129.90,
        8, 'O Cavaleiro das Trevas pronto para proteger Gotham.'),
    criar('coringa', 'Funko Pop Coringa', 'DC Comics', 'Edição padrão',
        129.90, 5, 'O maior rival do Batman com seu sorriso marcante.'),
    criar('mulher-maravilha', 'Funko Pop Mulher-Maravilha', 'DC Comics',
        'Edição padrão', 124.90, 10, 'Diana com o laço da verdade.'),
    criar('superman', 'Funko Pop Superman', 'DC Comics', 'Edição padrão',
        124.90, 9, 'O Homem de Aço com a capa vermelha.'),

    // Star Wars
    criar('darth-vader', 'Funko Pop Darth Vader', 'Star Wars',
        'Edição padrão', 139.90, 6, 'O lorde Sith com o sabre de luz vermelho.'),
    criar('grogu', 'Funko Pop Grogu', 'Star Wars', 'Edição padrão', 109.90, 15,
        'O pequeno Grogu, de The Mandalorian.'),
    criar('stormtrooper', 'Funko Pop Stormtrooper', 'Star Wars',
        'Edição padrão', 99.90, 11, 'Soldado do Império com armadura branca.'),

    // Pokémon
    criar('pikachu', 'Funko Pop Pikachu', 'Pokémon', 'Edição padrão', 99.90,
        15, 'O Pokémon mais famoso do mundo.'),
    criar('charmander', 'Funko Pop Charmander', 'Pokémon', 'Edição padrão',
        99.90, 10, 'O Pokémon de fogo com a chama na cauda.'),
    criar('eevee', 'Funko Pop Eevee', 'Pokémon', 'Edição padrão', 99.90, 8,
        'Eevee, o Pokémon das muitas evoluções.'),

    // Dragon Ball
    criar('goku', 'Funko Pop Goku', 'Dragon Ball', 'Edição padrão', 149.90, 5,
        'Goku em pose de batalha, queridinho dos colecionadores.'),
    criar('vegeta', 'Funko Pop Vegeta', 'Dragon Ball', 'Edição padrão',
        149.90, 4, 'O príncipe dos Saiyajins com sua armadura.'),

    // Harry Potter
    criar('harry-potter', 'Funko Pop Harry Potter', 'Harry Potter',
        'Edição padrão', 109.90, 10, 'Harry com varinha e uniforme de Hogwarts.'),
    criar('hermione', 'Funko Pop Hermione Granger', 'Harry Potter',
        'Edição padrão', 109.90, 9, 'Hermione com seus livros de feitiços.'),
    criar('rony', 'Funko Pop Rony Weasley', 'Harry Potter', 'Edição padrão',
        109.90, 9, 'Rony com o uniforme da Grifinória e sua varinha.'),
    criar('dumbledore', 'Funko Pop Alvo Dumbledore', 'Harry Potter',
        'Edição padrão', 119.90, 6, 'O diretor de Hogwarts com sua longa barba.'),
    criar('snape', 'Funko Pop Severo Snape', 'Harry Potter', 'Edição padrão',
        114.90, 7, 'O professor de Poções com sua capa preta.'),
    criar('hagrid', 'Funko Pop Rúbeo Hagrid', 'Harry Potter', 'Edição padrão',
        139.90, 5, 'O guardião das chaves de Hogwarts, em versão grande.'),
    criar('draco', 'Funko Pop Draco Malfoy', 'Harry Potter', 'Edição padrão',
        109.90, 8, 'Draco com o uniforme da Sonserina.'),
    criar('Voldemort-harry-potter', 'Funko Pop Voldemort Vs Harry Potter',
        'Harry Potter', 'Pacote com 2', 249.90, 3,
        'O duelo final entre Harry e Voldemort em um pacote especial.'),

    // Animes
    criar('naruto', 'Funko Pop Naruto', 'Naruto', 'Edição padrão', 119.90, 12,
        'Naruto Uzumaki com a bandana da Vila da Folha.'),
    criar('luffy', 'Funko Pop Luffy', 'One Piece', 'Edição padrão', 119.90, 9,
        'Monkey D. Luffy com o chapéu de palha.'),

    // Séries e Disney
    criar('eleven', 'Funko Pop Eleven', 'Stranger Things', 'Edição padrão',
        114.90, 7, 'Eleven, a heroína de Hawkins.'),
    criar('mike', 'Funko Pop Mike Wheeler', 'Stranger Things',
        'Edição padrão', 109.90, 8, 'Mike, o líder da turma de Hawkins.'),
    criar('dustin', 'Funko Pop Dustin Henderson', 'Stranger Things',
        'Edição padrão', 109.90, 8, 'Dustin com seu boné inconfundível.'),
    criar('hopper', 'Funko Pop Jim Hopper', 'Stranger Things', 'Edição padrão',
        114.90, 6, 'O xerife Hopper, protetor de Hawkins.'),
    criar('demogorgon', 'Funko Pop Demogorgon', 'Stranger Things',
        'Edição padrão', 129.90, 5, 'A criatura do Mundo Invertido.'),
    criar('vecna', 'Funko Pop Vecna', 'Stranger Things', 'Edição padrão',
        134.90, 4, 'O grande vilão do Mundo Invertido.'),
    criar('stitch', 'Funko Pop Stitch', 'Disney', 'Edição padrão', 109.90, 13,
        'O experimento 626 mais fofo do universo.'),
    criar('mickey', 'Funko Pop Mickey Mouse', 'Disney', 'Edição padrão',
        109.90, 12, 'O ratinho mais famoso do mundo.'),
    criar('cinderela', 'Funko Pop Cinderela', 'Disney', 'Edição padrão',
        114.90, 8, 'Cinderela com seu vestido de baile azul.'),
    criar('ariel', 'Funko Pop Ariel', 'Disney', 'Edição padrão', 114.90, 9,
        'A Pequena Sereia com sua cauda verde.'),
    criar('bela', 'Funko Pop Bela', 'Disney', 'Edição padrão', 114.90, 8,
        'Bela com o vestido amarelo de A Bela e a Fera.'),
    criar('malevola', 'Funko Pop Malévola', 'Disney', 'Edição padrão',
        124.90, 6, 'A vilã com seus chifres e cajado.'),
  ];
}
