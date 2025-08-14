import ExpoModulesCore
import UIKit
import CoreImage

class MyModuleView: ExpoView {
  let imageView = UIImageView()

  // Props from React Native
  @objc var filterName: String = "" {
    didSet {
      applyFilter()
    }
  }

  @objc var imageUri: String = "" {
    didSet {
      applyFilter()
    }
  }

  required init(appContext: AppContext? = nil) {
    super.init(appContext: appContext)
    addSubview(imageView)
  }

  override func layoutSubviews() {
    super.layoutSubviews()
    imageView.frame = bounds
  }

  private func applyFilter() {
    guard !filterName.isEmpty, !imageUri.isEmpty else {
      return
    }

    guard let url = URL(string: imageUri) else {
      print("Invalid image URI: \(imageUri)")
      return
    }

    // Try loading image from URL or local file
    var imageData: Data?

    if url.isFileURL {
      imageData = try? Data(contentsOf: url)
    } else {
      imageData = try? Data(contentsOf: url)
    }

    guard let data = imageData,
          let originalImage = UIImage(data: data),
          let ciImage = CIImage(image: originalImage) else {
      print("Failed to load image from URI")
      return
    }

    // Apply selected filter
    var filter: CIFilter?

    switch filterName {
      case "falseColor":
        filter = createFalseColorFilter(inputImage: ciImage)
      case "applySepiaTone":
        filter = createSepiaToneFilter(inputImage: ciImage)
      case "xRay":
        filter = xRay(inputImage: ciImage)
      case "zoomBlur":
        filter = zoomBlur(inputImage: ciImage)
      default:
        print("Unknown filter: \(filterName)")
        return
    }

    guard let outputCIImage = filter?.outputImage else {
      print("Failed to get output image from filter")
      return
    }

    let context = CIContext()
    guard let cgImage = context.createCGImage(outputCIImage, from: outputCIImage.extent) else {
      print("Failed to create CGImage")
      return
    }

    let filteredImage = UIImage(cgImage: cgImage)

    DispatchQueue.main.async {
      self.imageView.image = filteredImage
    }
  }

  // MARK: - Filters

  func createSepiaToneFilter(inputImage: CIImage) -> CIFilter? {
    guard let filter = CIFilter(name: "CISepiaTone") else { return nil }
    filter.setValue(inputImage, forKey: kCIInputImageKey)
    filter.setValue(1.0, forKey: kCIInputIntensityKey)
    return filter
  }

  func createFalseColorFilter(inputImage: CIImage) -> CIFilter? {
    guard let filter = CIFilter(name: "CIFalseColor") else { return nil }
    filter.setValue(inputImage, forKey: kCIInputImageKey)
    filter.setValue(CIColor(red: 1, green: 1, blue: 0), forKey: "inputColor0")
    filter.setValue(CIColor(red: 0, green: 0, blue: 1), forKey: "inputColor1")
    return filter
  }

  func xRay(inputImage: CIImage) -> CIFilter? {
    guard let filter = CIFilter(name: "CIColorInvert") else { return nil }
    filter.setValue(inputImage, forKey: kCIInputImageKey)
    return filter
  }

  func zoomBlur(inputImage: CIImage) -> CIFilter? {
    guard let filter = CIFilter(name: "CIZoomBlur") else { return nil }
    filter.setValue(inputImage, forKey: kCIInputImageKey)
    filter.setValue(CIVector(x: 150, y: 150), forKey: kCIInputCenterKey)
    filter.setValue(20.0, forKey: "inputAmount")
    return filter
  }
}
