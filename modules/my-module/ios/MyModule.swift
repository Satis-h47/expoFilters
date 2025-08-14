import ExpoModulesCore

public class MyModule: Module {
  public func definition() -> ModuleDefinition {
    Name("MyModule")

    Constants([
      "PI": Double.pi
    ])

    Events("onChange")

    Function("hello") {
      return "Hello world! 👋"
    }

    AsyncFunction("setValueAsync") { (value: String) in
      self.sendEvent("onChange", [
        "value": value
      ])
    }

    View(MyModuleView.self) {
      Prop("filterName") { (view: MyModuleView, filterName: String) in
        view.filterName = filterName
      }

      Prop("imageUri") { (view: MyModuleView, imageUri: String) in
        view.imageUri = imageUri
      }
    }
  }
}
