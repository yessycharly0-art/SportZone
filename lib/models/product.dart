import 'package:flutter/material.dart';

class Product {
  final String id;
  final String nombre;
  final String categoria;
  final int precio;
  final String descripcion;
  final double rating;
  final int resenas;
  final List<String> tallas;
  final String? imagenUrl;
  final IconData icono;

  const Product({
    required this.id,
    required this.nombre,
    required this.categoria,
    required this.precio,
    required this.descripcion,
    required this.icono,
    this.rating = 4.5,
    this.resenas = 100,
    this.tallas = const [],
    this.imagenUrl,
  });

  factory Product.fromMap(Map<String, dynamic> data, {required String id}) {
    final nombre = data['nombre'];
    final categoria = data['categoria'];
    final precio = data['precio'];
    final descripcion = data['descripcion'];
    final rating = data['rating'];
    final resenas = data['resenas'];
    final tallas = data['tallas'];
    final imagenUrl = data['imagenUrl'];

    if (nombre is! String ||
        categoria is! String ||
        precio is! num ||
        descripcion is! String ||
        (rating != null && rating is! num) ||
        (resenas != null && resenas is! num) ||
        (tallas != null &&
            (tallas is! List || tallas.any((talla) => talla is! String))) ||
        (imagenUrl != null && imagenUrl is! String)) {
      throw FormatException('Los datos del producto "$id" no son válidos.');
    }

    return Product(
      id: id,
      nombre: nombre,
      categoria: categoria,
      precio: precio.toInt(),
      descripcion: descripcion,
      icono: iconoCategoria[categoria] ?? Icons.fitness_center,
      rating: (rating as num?)?.toDouble() ?? 4.5,
      resenas: (resenas as num?)?.toInt() ?? 100,
      tallas: (tallas as List?)?.cast<String>() ?? const [],
      imagenUrl: imagenUrl as String?,
    );
  }

  Map<String, dynamic> toMap() => {
    'nombre': nombre,
    'categoria': categoria,
    'precio': precio,
    'descripcion': descripcion,
    'rating': rating,
    'resenas': resenas,
    'tallas': tallas,
    'imagenUrl': imagenUrl,
  };
}

const List<String> categorias = [
  'Fútbol',
  'Básquet',
  'Baseball',
  'Running',
  'Tenis',
  'Natación',
  'Voleibol',
  'Ciclismo',
  'Gimnasio',
  'Boxeo',
  'Yoga',
  'Senderismo',
  'Padel',
  'Accesorios',
  "Jersey's",
  'Deporte Motor',
];

const Map<String, IconData> iconoCategoria = {
  'Fútbol': Icons.sports_soccer,
  'Básquet': Icons.sports_basketball,
  'Baseball': Icons.sports_baseball,
  'Running': Icons.directions_run,
  'Tenis': Icons.sports_tennis,
  'Natación': Icons.pool,
  'Voleibol': Icons.sports_volleyball,
  'Ciclismo': Icons.directions_bike,
  'Gimnasio': Icons.fitness_center,
  'Boxeo': Icons.sports_mma,
  'Yoga': Icons.self_improvement,
  'Senderismo': Icons.hiking,
  'Padel': Icons.sports_tennis,
  'Accesorios': Icons.backpack,
  "Jersey's": Icons.checkroom,
  'Deporte Motor': Icons.sports_motorsports,
};

const List<Product> productos = [
  Product(
    id: 'p1',
    nombre: 'Balón Clásico',
    categoria: 'Fútbol',
    precio: 499,
    icono: Icons.sports_soccer,
    descripcion: 'Balón de fútbol cosido a máquina, ideal para entrenar y jugar en cancha.',
  ),
  Product(
    id: 'p2',
    nombre: 'Tenis Air Run',
    categoria: 'Running',
    precio: 1299,
    icono: Icons.directions_run,
    rating: 4.5,
    resenas: 126,
    tallas: ['25', '26', '27', '28', '29'],
    descripcion: 'Tenis ligeros con amortiguación reactiva y suela de alto agarre. Ideales para correr en asfalto y pista.',
  ),
  Product(
    id: 'p3',
    nombre: 'Balón Street',
    categoria: 'Básquet',
    precio: 449,
    icono: Icons.sports_basketball,
    descripcion:
        'Balón de basquetbol resistente para cancha exterior, con buen agarre.',
  ),
  Product(
    id: 'p4',
    nombre: 'Raqueta Elite',
    categoria: 'Tenis',
    precio: 1149,
    icono: Icons.sports_tennis,
    descripcion:
        'Raqueta ligera con marco reforzado para mayor control y potencia.',
  ),
  Product(
    id: 'p5',
    nombre: 'Balón Pro',
    categoria: 'Fútbol',
    precio: 998,
    icono: Icons.sports_soccer,
    descripcion:
        'Balón profesional termosellado, con excelente estabilidad de vuelo.',
  ),
  Product(
    id: 'p6',
    nombre: 'Guantes de Portero Grip',
    categoria: 'Fútbol',
    precio: 899,
    icono: Icons.sports_soccer,
    tallas: ['S', 'M', 'L', 'XL'],
    descripcion: 'Guantes con palma de alto agarre, ajuste en la muñeca y protección para entrenamientos y partidos.',
  ),
  Product(
    id: 'p7',
    nombre: 'Jersey Deportivo',
    categoria: 'Fútbol',
    precio: 749,
    icono: Icons.sports_soccer,
    tallas: ['S', 'M', 'L', 'XL'],
    descripcion: 'Jersey ligero y transpirable para jugar fútbol o apoyar a tu equipo favorito.',
  ),
  Product(
    id: 'p8',
    nombre: 'Botines para Césped',
    categoria: 'Fútbol',
    precio: 1599,
    icono: Icons.sports_soccer,
    tallas: ['25', '26', '27', '28', '29'],
    descripcion: 'Botines con tacos resistentes y ajuste cómodo para mejorar la tracción en la cancha.',
  ),
  Product(
    id: 'p9',
    nombre: 'Espinilleras Pro',
    categoria: 'Fútbol',
    precio: 349,
    icono: Icons.sports_soccer,
    descripcion: 'Espinilleras ligeras con cubierta rígida y acolchado interior para protegerte durante el juego.',
  ),
  Product(
    id: 'p10',
    nombre: 'Jersey de Basquetbol',
    categoria: 'Básquet',
    precio: 799,
    icono: Icons.sports_basketball,
    tallas: ['S', 'M', 'L', 'XL'],
    descripcion:
        'Jersey sin mangas, fresco y cómodo para entrenar o jugar basquetbol.',
  ),
  Product(
    id: 'p11',
    nombre: 'Tenis Court',
    categoria: 'Básquet',
    precio: 1699,
    icono: Icons.sports_basketball,
    tallas: ['25', '26', '27', '28', '29'],
    descripcion: 'Tenis con soporte lateral y suela de buen agarre para movimientos rápidos en la duela.',
  ),
  Product(
    id: 'p12',
    nombre: 'Balón de Basquetbol Pro',
    categoria: 'Básquet',
    precio: 599,
    icono: Icons.sports_basketball,
    descripcion: 'Balón con superficie texturizada para un mejor control en canchas interiores y exteriores.',
  ),
  Product(
    id: 'p13',
    nombre: 'Playera Running Dry',
    categoria: 'Running',
    precio: 599,
    icono: Icons.directions_run,
    tallas: ['S', 'M', 'L', 'XL'],
    descripcion: 'Playera ligera de secado rápido para mantenerte cómodo en tus carreras y entrenamientos.',
  ),
  Product(
    id: 'p14',
    nombre: 'Short Deportivo',
    categoria: 'Running',
    precio: 499,
    icono: Icons.directions_run,
    tallas: ['S', 'M', 'L', 'XL'],
    descripcion: 'Short con cintura ajustable y tela flexible para correr con libertad de movimiento.',
  ),
  Product(
    id: 'p15',
    nombre: 'Botella Deportiva',
    categoria: 'Running',
    precio: 249,
    icono: Icons.water_drop,
    descripcion: 'Botella reutilizable y ligera para mantenerte hidratado durante tus entrenamientos.',
  ),
  Product(
    id: 'p16',
    nombre: 'Pelotas de Tenis (3 piezas)',
    categoria: 'Tenis',
    precio: 299,
    icono: Icons.sports_tennis,
    descripcion: 'Paquete de tres pelotas con rebote consistente para prácticas y partidos recreativos.',
  ),
  Product(
    id: 'p17',
    nombre: 'Tenis Match',
    categoria: 'Tenis',
    precio: 1899,
    icono: Icons.sports_tennis,
    tallas: ['25', '26', '27', '28', '29'],
    descripcion: 'Calzado con suela de agarre y soporte para cambios de dirección en la cancha.',
  ),
  Product(
    id: 'p18',
    nombre: 'Overgrip para Raqueta',
    categoria: 'Tenis',
    precio: 129,
    icono: Icons.sports_tennis,
    descripcion: 'Cinta antideslizante que mejora el agarre de tu raqueta y absorbe la humedad.',
  ),
  Product(
    id: 'p19',
    nombre: 'Mochila Deportiva',
    categoria: 'Fútbol',
    precio: 899,
    icono: Icons.backpack,
    descripcion: 'Mochila amplia con compartimento ventilado para calzado y bolsillos para tus accesorios.',
  ),
  Product(
    id: 'p20',
    nombre: 'Conos de Entrenamiento',
    categoria: 'Fútbol',
    precio: 199,
    icono: Icons.sports,
    descripcion: 'Set de conos flexibles para ejercicios de velocidad, coordinación y control de balón.',
  ),
  Product(
    id: 'p21',
    nombre: 'Tobilleras Deportivas',
    categoria: 'Fútbol',
    precio: 289,
    icono: Icons.sports,
    descripcion: 'Soporte ligero y transpirable para dar estabilidad durante tus entrenamientos.',
  ),
  Product(
    id: 'p22',
    nombre: 'Aro de Basquetbol',
    categoria: 'Básquet',
    precio: 1199,
    icono: Icons.sports_basketball,
    descripcion: 'Aro resistente para practicar tiros y mejorar tu juego en casa o en la cancha.',
  ),
  Product(
    id: 'p23',
    nombre: 'Muñequeras (Par)',
    categoria: 'Básquet',
    precio: 179,
    icono: Icons.sports_basketball,
    descripcion: 'Muñequeras absorbentes y cómodas para mantener tus manos secas durante el partido.',
  ),
  Product(
    id: 'p24',
    nombre: 'Balón Mini Basquetbol',
    categoria: 'Básquet',
    precio: 329,
    icono: Icons.sports_basketball,
    descripcion: 'Balón ligero de tamaño compacto para practicar dribles y tiros en cualquier lugar.',
  ),
  Product(
    id: 'p25',
    nombre: 'Calcetas para Running',
    categoria: 'Running',
    precio: 199,
    icono: Icons.directions_run,
    tallas: ['S', 'M', 'L'],
    descripcion: 'Calcetas acolchadas con zonas transpirables para mayor comodidad en recorridos largos.',
  ),
  Product(
    id: 'p26',
    nombre: 'Cangurera Reflectante',
    categoria: 'Running',
    precio: 349,
    icono: Icons.directions_run,
    descripcion: 'Lleva tus objetos esenciales con ajuste cómodo y detalles reflectantes para correr de noche.',
  ),
  Product(
    id: 'p27',
    nombre: 'Gorra Running',
    categoria: 'Running',
    precio: 299,
    icono: Icons.directions_run,
    descripcion: 'Gorra ligera de secado rápido que ayuda a protegerte del sol durante tus carreras.',
  ),
  Product(
    id: 'p28',
    nombre: 'Raqueta Control',
    categoria: 'Tenis',
    precio: 1399,
    icono: Icons.sports_tennis,
    descripcion: 'Raqueta equilibrada para jugadores que buscan precisión y comodidad en cada golpe.',
  ),
  Product(
    id: 'p29',
    nombre: 'Mochila para Raquetas',
    categoria: 'Tenis',
    precio: 999,
    icono: Icons.backpack,
    descripcion: 'Mochila con espacio para raquetas, ropa y accesorios para tus partidos.',
  ),
  Product(
    id: 'p30',
    nombre: 'Muñequera para Tenis',
    categoria: 'Tenis',
    precio: 159,
    icono: Icons.sports_tennis,
    descripcion: 'Accesorio suave y absorbente para entrenar y competir con mayor comodidad.',
  ),
  Product(
    id: 'p31',
    nombre: 'Kit básico de ciclismo',
    categoria: 'Ciclismo',
    precio: 899,
    icono: Icons.directions_bike,
    imagenUrl: 'assets/images/productos/Kit basico de ciclismo.jpeg',
    descripcion:
        'Kit de ciclismo con botella, guantes y calcetas para tus recorridos.',
  ),
  Product(
    id: 'p32',
    nombre: 'Traje de ciclismo',
    categoria: 'Ciclismo',
    precio: 1999,
    icono: Icons.directions_bike,
    imagenUrl: 'assets/images/productos/Traje de ciclismo.jpeg',
    tallas: ['S', 'M', 'L', 'XL'],
    descripcion:
        'Conjunto de jersey y short acolchado, ligero y cómodo para rodar.',
  ),
  Product(
    id: 'p33',
    nombre: 'Casco de ciclismo',
    categoria: 'Ciclismo',
    precio: 1299,
    icono: Icons.directions_bike,
    imagenUrl: 'assets/images/productos/Casco de ciclismo.jpeg',
    descripcion:
        'Casco ventilado para acompañarte en tus recorridos en bicicleta.',
  ),
  Product(
    id: 'p34',
    nombre: 'Tenis de ciclismo',
    categoria: 'Ciclismo',
    precio: 1899,
    icono: Icons.directions_bike,
    imagenUrl: 'assets/images/productos/Tenis de ciclismo.jpeg',
    tallas: ['25', '26', '27', '28', '29'],
    descripcion:
        'Tenis de ciclismo con ajuste firme y suela diseñada para pedalear.',
  ),
  Product(
    id: 'p35',
    nombre: 'Shaker deportivo',
    categoria: 'Gimnasio',
    precio: 299,
    icono: Icons.fitness_center,
    imagenUrl: 'assets/images/productos/Shaker.jpeg',
    descripcion: 'Shaker reutilizable para mezclar y llevar tus bebidas al entrenamiento.',
  ),
  Product(
    id: 'p36',
    nombre: 'Tenis deportivos',
    categoria: 'Gimnasio',
    precio: 1299,
    icono: Icons.fitness_center,
    imagenUrl: 'assets/images/productos/Tenis deportivos.jpeg',
    tallas: ['25', '26', '27', '28', '29'],
    descripcion:
        'Tenis cómodos y ligeros para tus rutinas de gimnasio y entrenamiento.',
  ),
  Product(
    id: 'p37',
    nombre: 'Cinturón de levantamiento',
    categoria: 'Gimnasio',
    precio: 899,
    icono: Icons.fitness_center,
    imagenUrl: 'assets/images/productos/Cinturón.jpeg',
    descripcion:
        'Cinturón de soporte para acompañarte en ejercicios de fuerza.',
  ),
  Product(
    id: 'p38',
    nombre: 'Mancuerna de 12.5 kg',
    categoria: 'Gimnasio',
    precio: 1299,
    icono: Icons.fitness_center,
    imagenUrl: 'assets/images/productos/Mancuernas de diferntes pesos.jpeg',
    descripcion:
        'Mancuerna de 12.5 kg con agarre texturizado para entrenar fuerza.',
  ),
  Product(
    id: 'p39',
    nombre: 'Tapete de yoga',
    categoria: 'Yoga',
    precio: 799,
    icono: Icons.self_improvement,
    imagenUrl: 'assets/images/productos/Tapete de Yoga.jpeg',
    descripcion:
        'Tapete acolchado y antideslizante para practicar yoga con comodidad.',
  ),
  Product(
    id: 'p40',
    nombre: 'Pelota de yoga',
    categoria: 'Yoga',
    precio: 499,
    icono: Icons.self_improvement,
    imagenUrl: 'assets/images/productos/pelota de Yoga.jpeg',
    descripcion:
        'Pelota de estabilidad para ejercicios de equilibrio y flexibilidad.',
  ),
  Product(
    id: 'p41',
    nombre: 'Aro de ejercicios de yoga',
    categoria: 'Yoga',
    precio: 599,
    icono: Icons.self_improvement,
    imagenUrl: 'assets/images/productos/Aro de ejercicios de yoga.jpeg',
    descripcion:
        'Aro de yoga resistente para estiramientos y ejercicios de movilidad.',
  ),
  Product(
    id: 'p42',
    nombre: 'Bloque de yoga',
    categoria: 'Yoga',
    precio: 349,
    icono: Icons.self_improvement,
    imagenUrl: 'assets/images/productos/Banquito de Yoga.jpeg',
    descripcion: 'Bloque de apoyo para mejorar la estabilidad y la postura durante la práctica.',
  ),
  Product(
    id: 'p43',
    nombre: 'Guantes de boxeo',
    categoria: 'Boxeo',
    precio: 899,
    icono: Icons.sports_mma,
    imagenUrl: 'assets/images/productos/Guantes de Box.jpeg',
    descripcion:
        'Guantes acolchados para proteger las manos durante el entrenamiento.',
  ),
  Product(
    id: 'p44',
    nombre: 'Tenis de boxeo',
    categoria: 'Boxeo',
    precio: 1799,
    icono: Icons.sports_mma,
    imagenUrl: 'assets/images/productos/Tenis de Box.jpeg',
    tallas: ['25', '26', '27', '28', '29'],
    descripcion: 'Tenis ligeros de caña alta para brindar soporte durante tus movimientos.',
  ),
  Product(
    id: 'p45',
    nombre: 'Costal de boxeo',
    categoria: 'Boxeo',
    precio: 2499,
    icono: Icons.sports_mma,
    imagenUrl: 'assets/images/productos/Costal de Box.jpeg',
    descripcion: 'Costal resistente para practicar golpes y entrenar en casa o gimnasio.',
  ),
  Product(
    id: 'p46',
    nombre: 'Careta de boxeo',
    categoria: 'Boxeo',
    precio: 1199,
    icono: Icons.sports_mma,
    imagenUrl: 'assets/images/productos/Careta de Box.jpeg',
    descripcion:
        'Careta acolchada para protección durante las sesiones de boxeo.',
  ),
  Product(
    id: 'p47',
    nombre: 'Zapatos para senderismo',
    categoria: 'Senderismo',
    precio: 1899,
    icono: Icons.hiking,
    imagenUrl: 'assets/images/productos/Zapatos para senderismo.jpeg',
    tallas: ['25', '26', '27', '28', '29'],
    descripcion: 'Calzado de senderismo con suela de buen agarre para recorrer distintos caminos.',
  ),
  Product(
    id: 'p48',
    nombre: 'Mochila de senderismo',
    categoria: 'Senderismo',
    precio: 1299,
    icono: Icons.hiking,
    imagenUrl: 'assets/images/productos/Mochila de senderismo.jpeg',
    descripcion: 'Mochila con correas ajustables y espacio para llevar tu equipo de excursión.',
  ),
  Product(
    id: 'p49',
    nombre: 'Chamarra para senderismo',
    categoria: 'Senderismo',
    precio: 1999,
    icono: Icons.hiking,
    imagenUrl: 'assets/images/productos/Chamarra para senderismo.jpeg',
    tallas: ['S', 'M', 'L', 'XL'],
    descripcion: 'Chamarra ligera para mantenerte cómodo durante tus caminatas al aire libre.',
  ),
  Product(
    id: 'p50',
    nombre: 'Bastones para senderismo',
    categoria: 'Senderismo',
    precio: 999,
    icono: Icons.hiking,
    imagenUrl: 'assets/images/productos/Bastones para senderismo.jpeg',
    descripcion: 'Par de bastones con agarre cómodo para brindar apoyo en tus recorridos.',
  ),
  Product(
    id: 'p51',
    nombre: 'Mochila para accesorios de pádel',
    categoria: 'Padel',
    precio: 999,
    icono: Icons.sports_tennis,
    imagenUrl: 'assets/images/productos/Mochila para accesorios de Padel.jpeg',
    descripcion:
        'Mochila con espacio para llevar raqueta y accesorios de pádel.',
  ),
  Product(
    id: 'p52',
    nombre: 'Tenis para pádel',
    categoria: 'Padel',
    precio: 1799,
    icono: Icons.sports_tennis,
    imagenUrl: 'assets/images/productos/Tenis para Padel.jpeg',
    tallas: ['25', '26', '27', '28', '29'],
    descripcion: 'Tenis con suela de buen agarre para desplazarte con comodidad en la cancha.',
  ),
  Product(
    id: 'p53',
    nombre: 'Raqueta de pádel',
    categoria: 'Padel',
    precio: 2499,
    icono: Icons.sports_tennis,
    imagenUrl: 'assets/images/productos/Raqueta de Padel.jpeg',
    descripcion:
        'Raqueta ligera con superficie perforada para tus partidos de pádel.',
  ),
  Product(
    id: 'p54',
    nombre: 'Pelotas de pádel (3 piezas)',
    categoria: 'Padel',
    precio: 299,
    icono: Icons.sports_tennis,
    imagenUrl: 'assets/images/productos/Pelotas de Padel.jpeg',
    descripcion:
        'Bote con tres pelotas presurizadas para entrenar y jugar pádel.',
  ),
  Product(
    id: 'p55',
    nombre: 'Jersey del equipo más grande de México',
    categoria: "Jersey's",
    precio: 1399,
    icono: Icons.checkroom,
    imagenUrl:
        'assets/images/productos/Jersey del equipo más grande de México.jpeg',
    tallas: ['S', 'M', 'L', 'XL'],
    descripcion:
        'Jersey deportivo ligero para entrenar y apoyar a tu equipo favorito.',
  ),
  Product(
    id: 'p56',
    nombre: 'Jersey de compresión',
    categoria: "Jersey's",
    precio: 899,
    icono: Icons.checkroom,
    imagenUrl: 'assets/images/productos/Jersey de compresión.jpeg',
    tallas: ['S', 'M', 'L', 'XL'],
    descripcion:
        'Jersey de ajuste ceñido para acompañarte durante tus entrenamientos.',
  ),
  Product(
    id: 'p57',
    nombre: 'Jersey de basketball',
    categoria: "Jersey's",
    precio: 999,
    icono: Icons.checkroom,
    imagenUrl: 'assets/images/productos/Jersey de Basketball.jpeg',
    tallas: ['S', 'M', 'L', 'XL'],
    descripcion: 'Jersey sin mangas, ligero y cómodo para jugar basketball.',
  ),
  Product(
    id: 'p58',
    nombre: 'Jersey básico',
    categoria: "Jersey's",
    precio: 699,
    icono: Icons.checkroom,
    imagenUrl: 'assets/images/productos/Jersey Basica.jpeg',
    tallas: ['S', 'M', 'L', 'XL'],
    descripcion:
        'Jersey deportivo básico y transpirable para tus actividades físicas.',
  ),
  Product(
    id: 'p59',
    nombre: 'Botella deportiva',
    categoria: 'Accesorios',
    precio: 349,
    icono: Icons.backpack,
    imagenUrl: 'assets/images/productos/Botella.jpeg',
    descripcion: 'Botella reutilizable para mantenerte hidratado durante tus actividades.',
  ),
  Product(
    id: 'p60',
    nombre: 'Set de botellas deportivas',
    categoria: 'Accesorios',
    precio: 899,
    icono: Icons.backpack,
    imagenUrl: 'assets/images/productos/Botellas Deportivas.jpeg',
    descripcion: 'Colección de botellas deportivas para llevar tus bebidas al entrenamiento.',
  ),
  Product(
    id: 'p61',
    nombre: 'Cangurera deportiva',
    categoria: 'Accesorios',
    precio: 499,
    icono: Icons.backpack,
    imagenUrl: 'assets/images/productos/Cangurera Deportiva.jpeg',
    descripcion:
        'Cangurera ajustable con cierre para llevar tus objetos esenciales.',
  ),
  Product(
    id: 'p62',
    nombre: 'Cuerda para saltar',
    categoria: 'Accesorios',
    precio: 399,
    icono: Icons.backpack,
    imagenUrl: 'assets/images/productos/Cuerda para saltar.jpeg',
    descripcion:
        'Cuerda con mangos cómodos para ejercicios de cardio y coordinación.',
  ),
  Product(
    id: 'p63',
    nombre: 'Guantes deportivos',
    categoria: 'Accesorios',
    precio: 599,
    icono: Icons.backpack,
    imagenUrl: 'assets/images/productos/Guantes deportivos.jpeg',
    descripcion:
        'Guantes acolchados con agarre para proteger tus manos al entrenar.',
  ),
  Product(
    id: 'p64',
    nombre: 'Maleta deportiva',
    categoria: 'Accesorios',
    precio: 1299,
    icono: Icons.backpack,
    imagenUrl: 'assets/images/productos/Maleta deportiva.jpeg',
    descripcion: 'Maleta espaciosa para transportar ropa y equipo deportivo.',
  ),
  Product(
    id: 'p65',
    nombre: 'Mangas de compresión',
    categoria: 'Accesorios',
    precio: 399,
    icono: Icons.backpack,
    imagenUrl: 'assets/images/productos/Mangas de compresión.jpeg',
    descripcion: 'Mangas elásticas para brindar soporte y comodidad durante el ejercicio.',
  ),
  Product(
    id: 'p66',
    nombre: 'Toalla deportiva',
    categoria: 'Accesorios',
    precio: 299,
    icono: Icons.backpack,
    imagenUrl: 'assets/images/productos/Toalla Deportiva.jpeg',
    descripcion:
        'Toalla absorbente y compacta para llevar a tus entrenamientos.',
  ),
  Product(
    id: 'p67',
    nombre: 'Casco de automovilismo',
    categoria: 'Deporte Motor',
    precio: 2999,
    icono: Icons.sports_motorsports,
    imagenUrl: 'assets/images/productos/Casco.jpeg',
    descripcion:
        'Casco integral para tus sesiones de práctica de automovilismo.',
  ),
  Product(
    id: 'p68',
    nombre: 'Gorra de escudería',
    categoria: 'Deporte Motor',
    precio: 699,
    icono: Icons.sports_motorsports,
    imagenUrl: 'assets/images/productos/Gorra de escuderia.jpeg',
    descripcion:
        'Gorra deportiva con diseño de escudería para completar tu equipo.',
  ),
  Product(
    id: 'p69',
    nombre: 'Guantes para automovilismo',
    categoria: 'Deporte Motor',
    precio: 1199,
    icono: Icons.sports_motorsports,
    imagenUrl: 'assets/images/productos/Guantes.jpeg',
    tallas: ['S', 'M', 'L', 'XL'],
    descripcion:
        'Guantes con agarre y ajuste cómodo para tus sesiones de conducción.',
  ),
  Product(
    id: 'p70',
    nombre: 'Traje de automovilismo',
    categoria: 'Deporte Motor',
    precio: 4999,
    icono: Icons.sports_motorsports,
    imagenUrl: 'assets/images/productos/Nomex.jpeg',
    tallas: ['S', 'M', 'L', 'XL'],
    descripcion:
        'Traje de competencia de una pieza para practicar automovilismo.',
  ),
  Product(
    id: 'p71',
    nombre: 'Tenis para deporte motor',
    categoria: 'Deporte Motor',
    precio: 1899,
    icono: Icons.sports_motorsports,
    imagenUrl: 'assets/images/productos/Tenis para deporte Motor.jpeg',
    tallas: ['25', '26', '27', '28', '29'],
    descripcion: 'Calzado ligero con ajuste firme para tus actividades de automovilismo.',
  ),
  Product(
    id: 'p72',
    nombre: 'Pelota de baseball',
    categoria: 'Baseball',
    precio: 249,
    icono: Icons.sports_baseball,
    imagenUrl: 'assets/images/productos/Pelota de baseball.jpeg',
    descripcion: 'Pelota resistente para prácticas y partidos de baseball.',
  ),
  Product(
    id: 'p73',
    nombre: 'Guante de baseball',
    categoria: 'Baseball',
    precio: 1299,
    icono: Icons.sports_baseball,
    imagenUrl: 'assets/images/productos/Guante de baseball.jpeg',
    descripcion:
        'Guante acolchado para ayudarte a atrapar la pelota en el campo.',
  ),
  Product(
    id: 'p74',
    nombre: 'Mochila de baseball',
    categoria: 'Baseball',
    precio: 899,
    icono: Icons.sports_baseball,
    imagenUrl: 'assets/images/productos/Mochila de Baseball.jpeg',
    descripcion:
        'Mochila deportiva para llevar tu equipo y accesorios de baseball.',
  ),
];
