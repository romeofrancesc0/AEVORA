import Foundation

/// Temporary list of places in Las Palmas de Gran Canaria (coordinates are approximate).
///
/// The Map tab does not provide real places yet, so collections use this list.
/// Replace it with the real source once the map can supply places.
enum SamplePlaces {
    static let all: [SavedPlace] = [
        SavedPlace(
            id: "plaza-de-espana", name: "Plaza de España", category: .landmark,
            address: "Puerto, Las Palmas de Gran Canaria", latitude: 28.13447, longitude: -15.43509),
        SavedPlace(
            id: "playa-de-las-canteras", name: "Playa de Las Canteras", category: .beach,
            address: "Paseo de Las Canteras", latitude: 28.1410, longitude: -15.4365),
        SavedPlace(
            id: "playa-de-las-alcaravaneras", name: "Playa de las Alcaravaneras", category: .beach,
            address: "Avenida Marítima", latitude: 28.1325, longitude: -15.4220),
        SavedPlace(
            id: "catedral-de-santa-ana", name: "Catedral de Santa Ana", category: .landmark,
            address: "Plaza de Santa Ana, Vegueta", latitude: 28.1020, longitude: -15.4134),
        SavedPlace(
            id: "casa-de-colon", name: "Casa de Colón", category: .museum,
            address: "Calle Colón, Vegueta", latitude: 28.1023, longitude: -15.4150),
        SavedPlace(
            id: "caam", name: "Centro Atlántico de Arte Moderno", category: .museum,
            address: "Calle los Balcones, Vegueta", latitude: 28.1010, longitude: -15.4155),
        SavedPlace(
            id: "museo-elder", name: "Museo Elder de la Ciencia", category: .museum,
            address: "Parque Santa Catalina", latitude: 28.1386, longitude: -15.4298),
        SavedPlace(
            id: "mercado-del-puerto", name: "Mercado del Puerto", category: .food,
            address: "Calle Albareda, Puerto", latitude: 28.1405, longitude: -15.4287),
        SavedPlace(
            id: "mercado-de-vegueta", name: "Mercado de Vegueta", category: .food,
            address: "Calle Mendizábal, Vegueta", latitude: 28.1005, longitude: -15.4153),
        SavedPlace(
            id: "parque-doramas", name: "Parque Doramas", category: .nature,
            address: "Avenida Marítima", latitude: 28.1286, longitude: -15.4350),
        SavedPlace(
            id: "calle-mayor-de-triana", name: "Calle Mayor de Triana", category: .shopping,
            address: "Triana", latitude: 28.1055, longitude: -15.4180),
        SavedPlace(
            id: "castillo-de-la-luz", name: "Castillo de la Luz", category: .landmark,
            address: "Puerto de la Luz", latitude: 28.1495, longitude: -15.4305),
    ]
}

#if DEBUG
extension PlaceCollection {
    /// Example collections for SwiftUI previews.
    static var previewSamples: [PlaceCollection] {
        [
            PlaceCollection(
                name: "Beach days", symbol: "beach.umbrella.fill",
                places: SamplePlaces.all.filter { $0.category == .beach }),
            PlaceCollection(
                name: "Old town walk", symbol: "building.columns.fill",
                places: SamplePlaces.all.filter { ["catedral-de-santa-ana", "casa-de-colon", "caam", "mercado-de-vegueta"].contains($0.id) }),
            PlaceCollection(name: "Empty one", symbol: "star.fill"),
        ]
    }
}
#endif
