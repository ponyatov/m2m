model: component
description: qucs schematic component

component {
    // тип компонента
    type: component
    // позиционное обозначение
    name: RefDes
    // участие в моделировании
    active: bool = 0|1
    // позиция вставки
    x: coord,y: coord
    // смещение текста RefDes и атрибутов
    dx: coord, dy: coord
    // зеркальное отражение
    mirror: bool = 0|1
    // угол поворота
    rotate: angle
    // атрибуты
    attr {
        value:string
        visible:bool = 0|1
    }
}

R:component {
    name = r'R\d+'
    attr {
        R:unit = 1kOhm
        Tc1:float = 26.85
        Tc2:float = 0.0
        Symbol = european|US
    }
}

L:component {
    name = r'L\d+'

}

C:component {
    name = r'C\d+'
}
