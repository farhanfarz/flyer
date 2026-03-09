import SwiftUI

struct BrandRow: View {
    let brand: Brand

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            AsyncImage(url: brand.marketingImageURL) { phase in
                switch phase {
                case .empty:
                    Color.gray.opacity(0.2)
                        .overlay(ProgressView())
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                        .overlay(Color.black.opacity(0.15))
                case .failure:
                    Color.gray.opacity(0.3)
                        .overlay(Image(systemName: "photo").imageScale(.large))
                @unknown default:
                    Color.gray.opacity(0.2)
                }
            }
            .clipped()

            HStack(spacing: 8) {
                AsyncImage(url: brand.logoURL) { phase in
                    switch phase {
                    case .empty:
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(Color.white.opacity(0.7))
                            .frame(width: 44, height: 44)
                            .overlay(ProgressView())
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFit()
                            .frame(width: 48, height: 48)
                            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    case .failure:
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(Color.white.opacity(0.7))
                            .frame(width: 44, height: 44)
                            .overlay(Image(systemName: "bolt.slash").imageScale(.large))
                    @unknown default:
                        EmptyView()
                    }
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(brand.name)
                        .font(.headline)
                        .foregroundStyle(.white)
                        .shadow(radius: 2)
                }
                .padding(.vertical, 8)
            }
            .padding(12)
        }
        .frame(height: 160)
        .contentShape(Rectangle())
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(.white.opacity(0.1))
        )
        .listRowInsets(EdgeInsets())
    }
}

struct BrandCell: View {
    let brand: Brand

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            AsyncImage(url: brand.marketingImageURL) { phase in
                switch phase {
                case .empty:
                    Color.gray.opacity(0.2)
                        .overlay(ProgressView())
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                case .failure:
                    Color.gray.opacity(0.3)
                        .overlay(Image(systemName: "photo").imageScale(.large))
                @unknown default:
                    Color.gray.opacity(0.2)
                }
            }
            .clipped()

            AsyncImage(url: brand.logoURL) { phase in
                switch phase {
                case .empty:
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(Color.white.opacity(0.7))
                        .frame(width: 44, height: 44)
                        .overlay(ProgressView())
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFit()
                        .frame(width: 48, height: 48)
                        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                        .padding(12)
                case .failure:
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(Color.white.opacity(0.7))
                        .frame(width: 44, height: 44)
                        .overlay(Image(systemName: "bolt.slash").imageScale(.large))
                        .padding(12)
                @unknown default:
                    EmptyView()
                }
            }
        }
        .frame(height: 160)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

#Preview {
    List {
        ForEach(Brand.mocks) { brand in
            BrandRow(brand: brand)
        }
    }
}
