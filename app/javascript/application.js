// app/javascript/application.js

import "@hotwired/turbo-rails"
import { Application } from "@hotwired/stimulus"
import { eagerLoadControllersFrom } from "@hotwired/stimulus-loading"
import * as bootstrap from "bootstrap"

window.bootstrap = bootstrap

const application = Application.start()
window.Stimulus = application

eagerLoadControllersFrom("controllers", application)

/*
// Garante que Stimulus se reconecte após cada turbo:frame-load
document.addEventListener("turbo:frame-load", () => {
  application.load()
})
*/
