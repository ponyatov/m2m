grammar: shape
description: 'geometric shapes'

// length: number with optional measurement unit ("10mm", "5mil", "3px")
length : number unit.geometric?

// angle: положительный — по часовой стрелке (CW), отрицательный — против (CCW)
angle : number<-360..+360>

// single point (right/up coords): each coordinate may carry a unit
point {
    struct : x:length, y:length
    tuple  : tuple<length[2]>
    literal: length '@' length
}

line (
    width: length = 1px
    struct: from:point to:point
    tuple : tuple<point[2]>
)

// полилиния: две и более точек (через пробел или запятую)
pline : [line{2,}]

// дуга эллипса (овал): две концевые точки (from/to) — большая ось, и высота
// прогиба h (малая полуось) по нормали к хорде
arc ( from: point, to: point, h: length )

circle ( center: point, radius: number )

// // группировка фигур: '[' ... ']' с общими (по умолчанию) атрибутами,
// // наследуемыми всеми фигурами группы. Внутри контейнера директивы
// // 'name = value' задают атрибуты (layer, color, lw, rot, h, ...), которые
// // применяются к фигурам группы; фигура может сослаться на унаследованный
// // атрибут, указав его имя без значения ('line ... layer', 'arc ... h').
// // Вложенные контейнеры перекрывают атрибуты внешних. Пример см.
// // ved/lib/sch/L.ved: '[ layer = draw ... [ h = +50 ... arc ... h ] ]'
// group [
//     attr: '[' (attr '=' value)* shape* ']'  // с общими (по умолчанию) атрибутами
//     plain: '[' shape* ']'                   // без общих атрибутов
// ]

// shape : point | line | pline | arc | circle | group {
//     layer: ?layer
//     color: ?color
//     lw: ?line_width
//     rot: ?angle = 0
// }
