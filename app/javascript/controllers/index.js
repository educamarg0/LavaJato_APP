import { application } from "./application"
import ServicesController from "./services_controller"
import ModalController from "./modal_controller"
import ToggleController from "./toggle_controller"


application.register("toggle", ToggleController)
application.register("services", ServicesController)

application.register("modal", ModalController)
