[bits 16]
[org 100h]
jmp start

%include "HUZAIFA/M01.ASM"
%include "HUZAIFA/M02.ASM"
%include "HUZAIFA/M03.ASM"
%include "HUZAIFA/M04.ASM"
%include "HUZAIFA/M05.ASM"
%include "HUZAIFA/M06.ASM"
%include "FASIH/M07.ASM"
%include "FASIH/M08.ASM"
%include "HUZAIFA/M09.ASM"
%include "HUZAIFA/M10.ASM"
%include "FASIH/M11.ASM"
%include "FASIH/M12.ASM"
%include "FASIH/M13.ASM"
%include "FASIH/M14.ASM"
%include "FASIH/M15.ASM"

align 2
stackSpace times 1024 db 0
stackTop:
programEnd:
