// app/javascript/controllers/backdrop_fix.js
document.addEventListener("turbo:load", removeBackdrops)
document.addEventListener("turbo:frame-load", removeBackdrops)
document.addEventListener("turbo:submit-end", removeBackdrops)

function removeBackdrops() {
  setTimeout(() => {
    document.querySelectorAll(".modal-backdrop").forEach(el => el.remove())
    document.body.classList.remove("modal-open")
    document.body.style.overflow = "auto"
    document.body.style.paddingRight = ""
    console.log("🧹 Backdrop removido automaticamente após evento Turbo")
  }, 150) // pequeno delay pra garantir que o Turbo terminou o render
}
