//Compiler: rustc 1.85.0 (Cargo)
//Crate: ndarray v0.17.2

//brings the common ndarray traits and functions (like arr2 and dot) into scope
use ndarray::prelude::*;

fn main() {
    //let creates an immutable variable binding (type is inferred as Array2<i32>).
    //arr2 takes a borrowed 2D slice (&[...]) from the stack and allocates it on the heap.
    let matrix_a = arr2(&[[1,2,3],[4,1,2],[5,5,4]]); 
    
    //same thing here, binding a 3x2 Array2<i32> to matrix_b
    let matrix_b = arr2(&[[1,2],[3,2],[3,6]]);

    // .dot() comes from the Dot trait and borrows &matrix_b via reference so ownership isn't moved.
    // println! is a macro (shown by the !) and {} formats the output using the Display trait.
    println!("{}", matrix_a.dot(&matrix_b));
}
