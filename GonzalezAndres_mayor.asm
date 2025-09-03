.data
    promptNum: .asciiz "¿Cuántos números desea comparar (3-5)? "  # Mensaje para pedir la cantidad de números
    promptVal: .asciiz "Ingrese el número: "                     # Mensaje para pedir cada número
    resultMsg: .asciiz "El número mayor es: "                    # Mensaje antes de mostrar el máximo
    errorMsg:  .asciiz "Error: Debe ingresar entre 3 y 5 números.\n"  # Mensaje de error
    newline:   .asciiz "\n"                                      # Nueva línea para estética de salida

    .align 2               # Forzar que el array comience en dirección múltiplo de 4
array: .space 20           # Espacio reservado para 5 enteros (5 * 4 bytes)

.text
.globl main
main:
    # Pedir cantidad de números 
    li $v0, 4              # Código de syscall 4 (imprimir string)
    la $a0, promptNum      # Cargar dirección del mensaje "¿Cuántos números desea comparar?"
    syscall                # Imprimir mensaje
    
    # Leer la cantidad de números
    li $v0, 5              # Código de syscall 5 (leer entero)
    syscall                # Leer número ingresado por el usuario
    move $t0, $v0          # Guardar cantidad en $t0
    
    # Validar rango 
    li $t1, 3              # Valor mínimo permitido
    li $t2, 5              # Valor máximo permitido
    blt $t0, $t1, error    # Si cantidad < 3 ? error
    bgt $t0, $t2, error    # Si cantidad > 5 ? error
    
    #  Preparar para leer números 
    la $t3, array          # $t3 = dirección base del array
    li $t4, 0              # $t4 = contador de números leídos
    
#  Bucle de lectura de números 
read_loop:
    beq $t4, $t0, find_max # Si contador == cantidad, salir del bucle
    
    # Pedir número al usuario
    li $v0, 4              # Syscall imprimir string
    la $a0, promptVal      # Mensaje "Ingrese el número"
    syscall
    
    # Leer número
    li $v0, 5              # Syscall leer entero
    syscall                # Guardar entrada en $v0
    
    # Guardar en el array
    sll $t5, $t4, 2        # $t5 = contador * 4 (offset en bytes)
    add $t6, $t3, $t5      # $t6 = dirección base + offset
    sw $v0, 0($t6)         # Guardar número en array[contador]
    
    addi $t4, $t4, 1       # Incrementar contador
    j read_loop            # Repetir ciclo

# Buscar el número mayor 
find_max:
    lw $t5, 0($t3)         # $t5 = máximo = primer número del array
    li $t4, 1              # Empezar desde el segundo número (índice = 1)
    
compare_loop:
    bge $t4, $t0, show_result  # Si índice >= cantidad, terminar comparación
    
    # Calcular dirección del elemento actual
    sll $t6, $t4, 2        # $t6 = índice * 4
    add $t7, $t3, $t6      # $t7 = dirección base + offset
    lw $t8, 0($t7)         # $t8 = valor actual
    
    # Comparar con el máximo actual
    bge $t5, $t8, skip_update # Si max >= valor actual, no cambiar
    move $t5, $t8              # Si valor actual > max, actualizar max
    
skip_update:
    addi $t4, $t4, 1       # Avanzar al siguiente índice
    j compare_loop         # Repetir ciclo

#  Mostrar resultado 
show_result:
    li $v0, 4              # Syscall imprimir string
    la $a0, resultMsg      # Mensaje "El número mayor es:"
    syscall
    
    li $v0, 1              # Syscall imprimir entero
    move $a0, $t5          # Cargar el número mayor en $a0
    syscall
    
    li $v0, 4              # Syscall imprimir string
    la $a0, newline        # Imprimir salto de línea
    syscall
    
    j end                  # Ir al final del programa

#  Mensaje de error 
error:
    li $v0, 4              # Syscall imprimir string
    la $a0, errorMsg       # Cargar mensaje de error
    syscall

#  Fin del programa 
end:
    li $v0, 10             # Syscall para terminar el programa
    syscall
