[English](README.md) · **Español**

# DispelGlow

Hace que brillen los beneficios de Magia del objetivo y del foco enemigos cuando tu personaje puede purgarlos o disiparlos.

**Para World of Warcraft 3.3.5a (Wrath of the Lich King, compilación 12340).** No está hecho para Retail ni para los clientes Classic.

[![Latest release](https://img.shields.io/github/v/release/zxxdev/DispelGlow)](https://github.com/zxxdev/DispelGlow/releases/latest)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

<p align="center">
  <img src="docs/images/target-frame-glow.png" width="340" alt="El marco de un objetivo enemigo en el juego, con la barra de vida, la de recurso y el retrato. Debajo, los beneficios que son efectos de Magia tienen un borde amarillo brillante alrededor del icono; los demás no tienen ninguno.">
  <br><sub>Los beneficios de Magia que tu personaje puede quitar brillan; los demás, no.</sub>
</p>

En arenas y campos de batalla, purgar el beneficio correcto en el momento justo gana combates, pero el marco de objetivo del juego muestra todos los beneficios igual. A un mago le aparece un borde brillante en los beneficios que puede robar con Spellsteal; las demás clases que pueden quitar Magia a un enemigo no ven nada. DispelGlow les pone el mismo borde.

## Qué hace

El brillo aparece solo si tu personaje tiene alguno de estos hechizos (con su nombre en inglés):

| Clase | Hechizo |
|---|---|
| Chamán | Purge |
| Sacerdote | Dispel Magic, Mass Dispel |
| Cazador | Tranquilizing Shot |
| Guerrero | Shield Slam (ver el ajuste del escudo más abajo) |
| Brujo | Devour Magic, mientras el Felhunter está invocado |
| Mago | Nada que añadir: Spellsteal ya tiene el brillo del propio juego |

- Solo **enemigos**: un objetivo o foco amistoso nunca brilla.
- Solo beneficios de **Magia**: los que estos hechizos pueden quitar.
- Un personaje sin nivel suficiente para tener el hechizo no ve nada hasta que lo aprende. Después de reiniciar talentos o cambiar de especialización, lo vuelve a comprobar.
- Funciona con el cliente en cualquier idioma.

## Instalación

1. Descarga **DispelGlow-&lt;version&gt;.zip** de la [última versión publicada](https://github.com/zxxdev/DispelGlow/releases/latest) (no los ficheros "Source code").
2. Descomprímelo en la carpeta `Interface\AddOns` de tu carpeta de WoW. Te tiene que quedar `Interface\AddOns\DispelGlow`.
3. Reinicia el juego. Al actualizar, basta con `/reload`.

## Uso

No hay nada que configurar. Escribe `/dglow` (o `/dispelglow`) para saber si el brillo está activo. Contesta, en inglés, con una de estas frases:

```text
DispelGlow: on, with Shield Slam.
DispelGlow: off until a shield is equipped: Shield Slam needs one.
DispelGlow: off until the spell is learned (or, for a warlock, the Felhunter is out).
DispelGlow: off. This class has no spell that removes Magic from an enemy.
DispelGlow: nothing to add, Spellsteal already has the game's own glow.
```

Un guerrero ve el brillo lleve o no escudo, para saber qué beneficios puede quitar antes de volver a ponérselo. Si prefieres verlo solo con un escudo equipado, que es lo que pide Shield Slam, escribe `/dglow shield on`; con `/dglow shield off` vuelves a lo de antes. El ajuste se guarda por personaje y solo importa en un guerrero.

## Conviene saber

- Solo los marcos de objetivo y foco de la interfaz del juego. No cubre los de grupo, arena ni los de otros addons de marcos de unidad.
- Muestra lo que *se puede* quitar, no lo que merece la pena quitar.
- No comprueba el alcance, el tiempo de reutilización, el maná ni la ira.
- Tranquilizing Shot también quita efectos de Enfurecimiento; solo brillan los beneficios de Magia.

## ¿Problemas?

¿Has encontrado un fallo? Cuéntanoslo en las [incidencias](https://github.com/zxxdev/DispelGlow/issues).

## Licencia

[MIT](LICENSE). World of Warcraft es una marca registrada de Blizzard Entertainment; este addon no está afiliado ni respaldado por Blizzard.
