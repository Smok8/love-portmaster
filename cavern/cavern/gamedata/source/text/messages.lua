-- All messages that get displayed in a scroll

messages = {}

messages.blaster = {
  "¡Has conseguido el blaster!",
  "Apunta con el stick derecho\ny dispara con <R2> o <A>."
}
messages.blaster.img = sprites.pickups.blaster

messages.rocket = {
  "¡Has conseguido el lanzacohetes!",
  "Dispara con <R2> o <A> un misil\nque explota al impactar y\ncausa un daño enorme.",
  "Cambia de arma con <Y>,\n<L1> o <R1>."
}
messages.rocket.img = sprites.pickups.rocketLauncher

messages.harpoon = {
  "¡Has conseguido el arpón!",
  "Dispara lanzas con <R2> o <A>,\nincluso bajo el agua.",
}
messages.harpoon.img = sprites.pickups.spearGun

messages.aquaPack = {
  "¡Has conseguido el Aqua Pack!",
  "Tu traje ya puede\nsumergirse bajo el agua.",
}
messages.aquaPack.img = sprites.pickups.aquaPack

messages.health = {
  "¡Mejora de salud!",
  "Salud restaurada y\nsalud máxima +5.",
}
messages.health.img = sprites.pickups.health

messages.failedLoad = {
  "No hay partida guardada.",
}

messages.intro = {
  "31-1-2056              \n"
  .. "San Luis, Misuri, Estados Unidos     @\n\n"
  .. "El asteroide \"433 Eros\" se ha estrellado contra la Tierra,\na unos 48 km "
  .. "al suroeste de la ciudad.@El impacto ha destapado la\nentrada a unas cuevas "
  .. "inexploradas bajo tierra.      @\n\n"
  .. "En 2053 se descubrió que Eros albergaba una\nnueva forma de "
  .. "vida.@Se ha detectado movimiento bajo la\nsuperficie del impacto: esas formas de vida\nalienígenas han migrado a las cuevas."
  .. "      @\n\n"
  .. "Enviamos a un experto a investigar."

}

messages.tutorial = {
  "Muévete con el stick izquierdo.\nApunta con el derecho.",
}
