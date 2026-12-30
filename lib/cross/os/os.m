model: os
description: generic operation system

os:[component] {
    boot:bootloader // load & run
    alloc:allocator // memory management
    sched:scheduler // multitasking
    mq:pqueue[]     // async IPC
}

// boot os from loadable media
bootloader:component {
    ?cdrom:proc // vbox .iso / retro install
    ?usb:proc   // install/live
    ?ide:proc   // vbox .image / retro
    ?net:proc   // diskless / cluster
    ?fdd:proc   // dead legacy
    ?scsi:proc  // legacy server
}

// task scheduler
scheduler:component { task[] }
task {
    name:id
    prio:int
    wait:bool
}

allocator:component
