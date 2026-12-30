model: os
description: generic operation system

os:[component] {
    boot:bootloader // load & run
    alloc:allocator // memory management
    sched:scheduler // multitasking
    ipc:mq          // async IPC
    lib:libc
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
scheduler:component { task<prio,task[pid.max]> }
pid:uint
task {
    name:id
    prio:int
    wait:bool
}

allocator:component {
    used:region[]       // used memory blocks
    free:region[]       // free memory blocks
    protected:region[]  // protected memory blocks (rom/io/mmap, gaps,..)
    malloc:fn
    free:fn
}
