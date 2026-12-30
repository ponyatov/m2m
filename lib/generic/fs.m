model: fs
description: 'generic filesystem'

path: id ('/' id)*
extension: id
file:iterable path ('.' extension)*
dir:tree path

text:file
binary:file
executable:file

tuple: any (',' any)+
list: '[' any* ']'
map: '{' (key:any)* '}'
container : tuple | list | map

media:size {
    fn size = chunk.size * chunk.max
    chunk {
        size:uint<byte> // size in bytes
        max:uint        // max chunk count
    }
    rnd {
        read:fn(chunk:uint<chunk>,count:uint<chunk>,data:void)
        write:fn(data:void,chunk:uint<chunk>,count:uint<chunk>)
    }
    seq {
        seek:fn(chunk:uint)
    }
}
