import 'dart:convert';

class Giocatore {
  final String nome;
  int? contrada;
  
  Giocatore({ required this.nome, this.contrada });

  factory Giocatore.fromJson(Map<String, dynamic> json) {
    return Giocatore(
      nome: json['nome'] as String,
      contrada: json['contrada'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nome': nome,
      'contrada': contrada,
    };
  }
}

class Vittorie {
  final int luglio;
  final int agosto;
  final int straordinario;
  final int cuffia;

  const Vittorie({
    this.luglio = 0,
    this.agosto = 0,
    this.straordinario = 0,
    this.cuffia = 0,
  });

  factory Vittorie.fromJson(Map<String, dynamic> json) {
    return Vittorie(
      luglio: json['luglio'] as int? ?? 0,
      agosto: json['agosto'] as int? ?? 0,
      straordinario: json['straordinario'] as int? ?? 0,
      cuffia: json['cuffia'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'luglio': luglio,
      'agosto': agosto,
      'straordinario': straordinario,
      'cuffia': cuffia,
    };
  }
}

class Contrada {
  final int id;
  final String nome;
  final String nomeCompleto;
  final int popolo;
  final int denaro;
  final Vittorie vittorie;

  const Contrada({
    required this.id,
    required this.nome, 
    required this.nomeCompleto,
    required this.popolo,
    required this.denaro,
    required this.vittorie,
  });

  factory Contrada.fromJson(Map<String, dynamic> json) {
    return Contrada(
      id: json['id'] as int,
      nome: json['nome'] as String,
      nomeCompleto: json['nomeCompleto'] as String,
      popolo: json['popolo'] as int? ?? 0,
      denaro: json['denaro'] as int? ?? 0,
      vittorie: json['vittorie'] != null
          ? Vittorie.fromJson(json['vittorie'] as Map<String, dynamic>)
          : const Vittorie(),,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nome': nome,
      'nomeCompleto': nomeCompleto,
      'popolo': popolo,
      'denaro': denaro,
      'vittorie': vittorie.toJson(),
    };
  }
}

class StatistichePersonali {
  final int corsi;
  final int vinti;
  final int tratte;

  const StatistichePersonali({
    required this.corsi,
    required this.vinti,
    this.tratte = 0
  });

  factory StatistichePersonali.fromJson(Map<String, dynamic> json) {
    return StatistichePersonali(
      corsi: json['corsi'] as int? ?? 0,
      vinti: json['vinti'] as int? ?? 0,
      tratte: json['tratte'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'corsi': corsi,
      'vinti': vinti,
      'tratte': tratte,
    };
  }
}

enum ColoreCavallo {
  baio,
  sauro,
  grigio;

  static ColoreCavallo fromString(String color) {
    return ColoreCavallo.values.firstWhere(
      (e) => e.name == color,
      orElse: () => ColoreCavallo.baio,
    );
  }
}

class Cavallo {
  final int id;
  final String nome;
  final int eta;
  final ColoreCavallo colore;
  final StatistichePersonali stats;
  final double velocita;
  final double reattivita;

  const Cavallo({
    required this.id,
    required this.nome, 
    required this.eta,
    required this.colore,
    required this.stats,
    required this.velocita,
    required this.reattivita,
  });

  factory Cavallo.fromJson(Map<String, dynamic> json) {
    return Cavallo(
      id: json['id'] as int,
      nome: json['nome'] as String,
      eta: json['eta'] as int,
      colore: ColoreCavallo.fromString(json['colore'] as String),
      stats: StatistichePersonali.fromJson(json['stats'] as Map<String, dynamic>),
      velocita: json['velocita'] as double,
      reattivita: json['reattivita'] as double,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nome': nome,
      'eta': eta,
      'colore': colore.name,
      'stats': stats.toJson(),
      'velocita': velocita,
      'reattivita': reattivita,
    };
  }
}

class Fantino {
  final int id;
  final String nome;
  final String soprannome;
  final int eta;
  final StatistichePersonali stats;
  final double abilitaMossa; // Valore da 1 a 10
  final double abilitaGuida; // Valore da 1 a 10

  const Fantino({
    required this.id,
    required this.nome,
    required this.soprannome,
    required this.eta,
    required this.stats,
    required this.abilitaGuida,
    required this.abilitaMossa,
  });

  String get nomeCompletoFormatted =>
      soprannome.isNotEmpty ? '$nome detto "$soprannome"' : nome;

  factory Fantino.fromJson(Map<String, dynamic> json) {
    return Fantino(
      id: json['id'] as int,
      nome: json['nome'] as String,
      soprannome: json['soprannome'] as String,
      eta: json['eta'] as int,
      stats: StatistichePersonali.fromJson(json['stats'] as Map<String, dynamic>),
      abilitaGuida: json['abilitaGuida'] as double,
      abilitaMossa: json['abilitaMossa'] as double,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nome': nome,
      'soprannome': soprannome,
      'eta': eta,
      'stats': stats.toJson(),
      'etabilitaGuidaa': abilitaGuida,
      'abilitaMossa': abilitaMossa,
    };
  }
}

class Accoppiata {
  final Cavallo cavallo;
  Fantino? fantino;
  final Contrada contrada;
  Giocatore? giocatore;

  Accoppiata({
    required this.contrada,
    required this.cavallo,
    this.fantino,
    this.giocatore,
  });

  factory Accoppiata.fromJson(Map<String, dynamic> json) {
    return Accoppiata(
      contrada: Contrada.fromJson(json['contrada'] as Map<String, dynamic>),
      cavallo: Cavallo.fromJson(json['cavallo'] as Map<String, dynamic>),
      fantino: json['fantino'] != null
          ? Fantino.fromJson(json['fantino'] as Map<String, dynamic>)
          : null,
      giocatore: json['giocatore'] != null
          ? Giocatore.fromJson(json['giocatore'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'cavallo': cavallo.toJson(),
      'contrada': contrada.toJson(),
      'fantino': fantino?.toJson(),
      'giocatore': giocatore?.toJson(),
    };
  }
}
