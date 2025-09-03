.data
    promptCount: .asciiz "¿Cuántos términos de la serie Fibonacci desea generar? "
    msgSeries:   .asciiz "Serie Fibonacci: "
    msgSum:      .asciiz "\nSuma de la serie: "
    comma:       .asciiz ", "         # Separador entre números
    newline:     .asciiz "\n"         # Salto de línea final

.text
.globl main
main:
    # Pedir cantidad de términos
    li $v0, 4                  # Syscall para imprimir string
    la $a0, promptCount        # Dirección del mensaje
    syscall                    # Imprimir mensaje
    
    # Leer cantidad de términos
    li $v0, 5                  # Syscall para leer entero
    syscall                    # Guardar entrada en $v0
    move $t0, $v0              # $t0 = número de términos a generar
    
    # Verificar que n > 0
    blez $t0, end              # Si n <= 0, terminar programa
    # Mostrar encabezado
    li $v0, 4                  # Syscall para imprimir string
    la $a0, msgSeries          # Dirección del mensaje "Serie Fibonacci:"
    syscall
    # Inicializar variables
    li $t1, 0                  # $t1 = término anterior (fib[i-2])
    li $t2, 1                  # $t2 = término actual   (fib[i-1])
    li $t3, 0                  # $t3 = contador de términos
    li $t4, 0                  # $t4 = suma acumulada

    # Caso especial: n = 1
    li $t5, 1                  # Comparar con 1
    bne $t0, $t5, check_two    # Si n != 1, saltar
    
    # Imprimir solo el primer término (0)
    li $v0, 1                  # Syscall imprimir entero
    move $a0, $t1              # $a0 = 0
    syscall
    move $t4, $t1              # suma = 0
    j show_sum                 # Ir a mostrar suma
    
# Caso especial: n >= 2
check_two:
    li $t5, 2                  # Comparar con 2
    blt $t0, $t5, fib_loop     # Si n < 2, ir a ciclo normal
    
    # Si n >= 2, continuar directamente al ciclo
    j fib_loop
# Bucle principal Fibonacci
fib_loop:
    bge $t3, $t0, show_sum     # Si contador >= n, mostrar suma
    
    # Imprimir término actual
    li $v0, 1                  # Syscall imprimir entero
    move $a0, $t1              # $a0 = término actual
    syscall
    
    # Imprimir separador si no es el último término
    addi $t5, $t3, 1           # $t5 = contador + 1
    beq $t5, $t0, no_separator # Si ya es el último, saltar
    li $v0, 4                  # Syscall imprimir string
    la $a0, comma              # ", "
    syscall
    
no_separator:
    # Sumar término actual a la suma
    add $t4, $t4, $t1          # suma += término actual
    
    # Calcular siguiente término Fibonacci
    add $t6, $t1, $t2          # $t6 = siguiente = anterior + actual
    move $t1, $t2              # anterior = actual
    move $t2, $t6              # actual = siguiente
    
    # Incrementar contador
    addi $t3, $t3, 1           # contador++
    j fib_loop                 # Repetir ciclo
 
# Mostrar suma final
show_sum:
    # Imprimir mensaje "Suma de la serie:"
    li $v0, 4
    la $a0, msgSum
    syscall
    
    # Imprimir la suma acumulada
    li $v0, 1
    move $a0, $t4
    syscall
    
    # Imprimir salto de línea
    li $v0, 4
    la $a0, newline
    syscall
# Terminar programa
end:
    li $v0, 10                 # Syscall para salir
    syscall
