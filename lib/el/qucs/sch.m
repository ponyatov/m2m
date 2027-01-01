model: sch
description: qucs .sch format specification

axes.Y = top-down
coord:unit.geometric = mil/10

// файл схемы Qucs (Qucs Schematic): XML-подобный текстовый формат, *.sch
sch:file<qucs,eda.sch,XML> {
    Qucs
    Properties
    Symbol
    Components
    Wires
    Diagrams
    Paintings
}

// заголовок файла — первая строка вида "<Qucs Schematic ВЕРСИЯ>"
Qucs {
    // литерал типа документа ("Schematic" — схема)
    Schematic
    // версия формата, которой сохранён файл (напр. 26.2.0)
    version
}

// свойства документа схемы — секция <Properties>
Properties {
    View
    Grid
    // имя файла результатов моделирования (*.dat)
    DataSet = file<dat>
    // имя файла отображения данных/графиков (*.dpl)
    DataDisplay = file<dpl>
    // автоматически открывать окно данных после расчёта
    OpenDisplaybool = 0|1
    // имя файла скрипта постобработки (*.m, Octave/MATLAB)
    Script = file<octave>
    // запускать скрипт постобработки после расчёта
    RunScript:bool = 0|1
    // показывать рамку чертежа со штампом
    showFrame:bool = 0|1
    // текст штампа рамки: поле "Title" (название)
    FrameText0:string ?= '$(TITLE)'
    // текст штампа рамки: поле "Drawn By:" (исполнитель)
    FrameText1:string ?= '(c) ${AUTHOR} <$EMAIL>'
    // текст штампа рамки: поле "Date:" (дата)
    FrameText2:string ?= 'Date: ${NOW}'
    // текст штампа рамки: поле "Revision:" (ревизия)
    FrameText3:string ?= 'Revision:'
}

// конфигурация видимой области редактора схемы
View {
    // видимая область окна схемы
    rect x1:coord,y1:coord,x2:coord,y2:coord
    // zoom ratio
    zoom:float
    // смещение прокрутки
    scroll {
        x:coord
        y:coord
    }
}

// сетка
Grid {
    // шаг по X
    stepx:coord
    // шаг по Y
    stepy:coord
    // отображать сетку
    show:bool = 0|1
}

// графический символ схемы — секция <Symbol>
// задаётся, когда схема используется как подсхема (компонент)
Symbol {
    // .ID X Y RefDes "свойство=значение=..." — условное обозначение и позиция
    // .PortSym X Y N угол видимость — вывод (порт) символа
    // Line / EArc / Rectangle / Ellipse / Text — графические примитивы
}

// компоненты схемы — секция <Components>
Components: component[]

// проводники (электрические соединения) — секция <Wires>
Wires [
    <x1:coord y1:coord x2:coord y2:coord
    // метка цепи: текст (label) и координаты её отрисовки на схеме
    // (labelx,labely) и расстояние точки привязки метки shift вдоль линнии
    label:string labelx:coord labely:coord shift:coord
    start_voltage:string<number>
    (color:0|#RGB line_width:int ?= 2)?
]

// графики/диаграммы результатов моделирования — секция <Diagrams>
Diagrams {
    // описание типа диаграммы (Cartesian, Smith, Tabular, ...)
    // и набор отображаемых величин с осями
}

// графические элементы оформления чертежа — секция <Paintings>
Paintings {
    // Line / Arrow — линии и стрелки
    // Rectangle / Ellipse — прямоугольники и эллипсы (пустые/заполненные)
    // Text — текст (поддерживает TeX-синтаксис)
}
