.data
    promptNum: .asciiz "¿Cuántos números desea comparar (3-5)? "
    promptVal: .asciiz "Ingrese el número: "
    resultMsg: .asciiz "El número menor es: "
    errorMsg:  .asciiz "Error: Debe ingresar entre 3 y 5 números.\n"
    newline:   .asciiz "\n"

    .align 2               # Forzar alineación a múltiplo de 4 bytes
array: .space 20           # Espacio para 5 enteros (5 * 4 bytes)

.text
.globl main
main:
    # Pedir cantidad de números
    li $v0, 4                  # Syscall para imprimir string
    la $a0, promptNum          # Cargar dirección del mensaje
    syscall                    # Imprimir mensaje
    
    # Leer cantidad de números
    li $v0, 5                  # Syscall para leer entero
    syscall                    # Leer entrada del usuario
    move $t0, $v0              # $t0 = cantidad de números
    
    # Verificar rango válido (3-5)
    li $t1, 3                  # Cargar valor mínimo
    li $t2, 5                  # Cargar valor máximo
    blt $t0, $t1, error        # Si cantidad < 3, mostrar error
    bgt $t0, $t2, error        # Si cantidad > 5, mostrar error
    
    # Inicializar para leer números
    la $t3, array              # $t3 = dirección base del array
    li $t4, 0                  # $t4 = contador de números leídos
    
read_loop:
    beq $t4, $t0, find_min     # Si contador == cantidad, ir a buscar mínimo
    
    # Pedir número al usuario
    li $v0, 4                  # Syscall para imprimir string
    la $a0, promptVal          # Cargar mensaje "Ingrese el número"
    syscall                    # Imprimir mensaje
    
    # Leer número
    li $v0, 5                  # Syscall para leer entero
    syscall                    # Leer entrada del usuario
    
    # Calcular posición en array y guardar
    sll $t5, $t4, 2            # $t5 = contador * 4 (offset en bytes)
    add $t6, $t3, $t5          # $t6 = dirección base + offset
    sw $v0, 0($t6)             # Guardar número en array[contador]
    
    # Incrementar contador y continuar
    addi $t4, $t4, 1           # Incrementar contador
    j read_loop                # Volver al inicio del ciclo

find_min:
    # Inicializar mínimo con el primer elemento
    lw $t5, 0($t3)             # $t5 = min = array[0]
    li $t4, 1                  # $t4 = índice = 1 (empezar desde segundo elemento)
    
compare_loop:
    bge $t4, $t0, show_result  # Si índice >= cantidad, mostrar resultado
    
    # Calcular dirección del elemento actual
    sll $t6, $t4, 2            # $t6 = índice * 4 (offset en bytes)
    add $t7, $t3, $t6          # $t7 = dirección base + offset
    lw $t8, 0($t7)             # $t8 = array[índice]
    
    # Comparar con el mínimo actual
    ble $t5, $t8, skip_update  # Si min <= array[índice], no actualizar
    move $t5, $t8              # Si no, min = array[índice]
    
skip_update:
    addi $t4, $t4, 1           # Incrementar índice
    j compare_loop             # Continuar ciclo de comparación

show_result:
    # Mostrar mensaje de resultado
    li $v0, 4                  # Syscall para imprimir string
    la $a0, resultMsg          # Cargar mensaje "El número menor es:"
    syscall                    # Imprimir mensaje
    
    # Mostrar el número menor
    li $v0, 1                  # Syscall para imprimir entero
    move $a0, $t5              # Mover el mínimo a $a0
    syscall                    # Imprimir el número menor
    
    # Imprimir nueva línea
    li $v0, 4                  # Syscall para imprimir string
    la $a0, newline            # Cargar nueva línea
    syscall                    # Imprimir nueva línea
    
    j end                      # Ir al final del programa

error:
    # Mostrar mensaje de error
    li $v0, 4                  # Syscall para imprimir string
    la $a0, errorMsg           # Cargar mensaje de error
    syscall                    # Imprimir mensaje de error

end:
    # Terminar programa
    li $v0, 10                 # Syscall para terminar programa
    syscall                    # Terminar ejecución
