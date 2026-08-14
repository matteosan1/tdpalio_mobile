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
          : const Vittorie(),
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
  final int scatto;
  final int resistenza;
  final int velocita;
  final int precisione;

  const Cavallo({
    required this.id,
    required this.nome, 
    required this.eta,
    required this.colore,
    required this.stats,
    required this.scatto,
    required this.resistenza,
    required this.velocita,
    required this.precisione,
  });

  factory Cavallo.fromJson(Map<String, dynamic> json) {
    return Cavallo(
      id: json['id'] as int,
      nome: json['nome'] as String,
      eta: json['eta'] as int,
      colore: ColoreCavallo.fromString(json['colore'] as String),
      stats: StatistichePersonali.fromJson(json['stats'] as Map<String, dynamic>),
      scatto: json['scatto'] as int,
      resistenza: json['resistenza'] as int,
      velocita: json['velocita'] as int,
      precisione: json['prontezza'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nome': nome,
      'eta': eta,
      'colore': colore.name,
      'stats': stats.toJson(),
      'scatto': scatto,
      'resistenza': resistenza,
      'velocita': velocita,
      'precisione': precisione,
    };
  }

  double B() {
    return 0.35*scatto + 0.3*velocita + 0.20*resistenza + 0.15*precisione;
  }
}

class Fantino {
  final int id;
  final String nome;
  final String soprannome;
  final int eta;
  final StatistichePersonali stats;
  final int prontezza;
  final int bravura;
  final int cattiveria;
  List<int> rapporti;

  Fantino({
    required this.id,
    required this.nome,
    required this.soprannome,
    required this.eta,
    required this.stats,
    required this.prontezza,
    required this.bravura,
    required this.cattiveria,
    List<int>? rapporti,
  }) : rapporti = rapporti ?? List.filled(17, 6);

  String get nomeCompletoFormatted =>
      soprannome.isNotEmpty ? '$nome detto "$soprannome"' : nome;

  factory Fantino.fromJson(Map<String, dynamic> json) {
    return Fantino(
      id: json['id'] as int,
      nome: json['nome'] as String,
      soprannome: json['soprannome'] as String,
      eta: json['eta'] as int,
      stats: StatistichePersonali.fromJson(json['stats'] as Map<String, dynamic>),
      prontezza: json['prontezza'] as int,
      cattiveria: json['cattiveria'] as int,
      bravura: json['bravura'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nome': nome,
      'soprannome': soprannome,
      'eta': eta,
      'stats': stats.toJson(),
      'prontezza': prontezza,
      'cattiveria': cattiveria,
      'bravura': bravura,
    };
  }

  double B() {
    return 0.35*prontezza + 0.45*bravura + 0.2*cattiveria;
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
