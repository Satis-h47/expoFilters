import ExpoModulesCore
import UIKit
import CoreImage.CIFilterBuiltins

class MyModuleView: ExpoView {
  let imageView = UIImageView()

  required init(appContext: AppContext? = nil) {
    super.init(appContext: appContext)
    addSubview(imageView)
  }

  override func layoutSubviews() {
    super.layoutSubviews()
    imageView.frame = bounds
  }

  func applyFilter(filterName: String) {
    guard let originalImage = UIImage(named: "profile") else {
      fatalError("Image not found")
    }

    guard let ciImage = CIImage(image: originalImage) else {
      fatalError("Unable to create CIImage from UIImage")
    }

    var filter: CIFilter?

    if filterName == "falseColor" {
      filter = createFalseColorFilter(inputImage: ciImage)
    } else if filterName == "applySepiaTone" {
      filter = createSepiaToneFilter(inputImage: ciImage)
    } else if filterName == "xRay" {
      filter = xRay(inputImage: ciImage)
    } else if filterName == "zoomBlur" {
      filter = zoomBlur(inputImage: ciImage)
    } else {
      print("Unknown filter: \(filterName)")
      return
    }

    guard let outputCIImage = filter?.outputImage else {
      fatalError("Unable to get output image from filter")
    }

    let context = CIContext()
    guard let cgImage = context.createCGImage(outputCIImage, from: outputCIImage.extent) else {
      fatalError("Unable to create CGImage from CIImage")
    }

    let filteredImage = UIImage(cgImage: cgImage)
    imageView.image = filteredImage
  }

  // MARK: - Filters

  func createSepiaToneFilter(inputImage: CIImage) -> CIFilter {
    let filter = CIFilter.sepiaTone()
    filter.inputImage = inputImage
    filter.intensity = 5.0
    return filter
  }

  func createFalseColorFilter(inputImage: CIImage) -> CIFilter {
    let filter = CIFilter.falseColor()
    filter.inputImage = inputImage
    filter.color0 = CIColor(red: 1, green: 1, blue: 0) // Yellow
    filter.color1 = CIColor(red: 0, green: 0, blue: 1) // Blue
    return filter
  }

  func xRay(inputImage: CIImage) -> CIFilter{
    let filter = CIFilter.xRay()
    filter.setDefaults()
    filter.setValue(inputImage, forKey: kCIInputImageKey)
    return filter
  }

  func zoomBlur(inputImage: CIImage, inputCenter: CIVector = CIVector(x: 150.0, y:150.0), inputAmount: NSNumber = 20) -> CIFilter{
    let filter = CIFilter.zoomBlur()
    filter.setDefaults()
    filter.setValue(inputImage, forKey: kCIInputImageKey)
    filter.setValue(inputCenter, forKey: kCIInputCenterKey)
    filter.setValue(inputAmount, forKey: "inputAmount")
    return filter
  }
}
