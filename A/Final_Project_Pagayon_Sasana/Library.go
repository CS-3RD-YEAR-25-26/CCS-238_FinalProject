package main

import (
	"bufio"
	"fmt"
	"os"
	"strings"
)

type Book struct {
	ID          string
	Title       string
	Author      string
	IsBorrowed  bool
}

func isBackCommand(input string) bool {
	lower := strings.ToLower(strings.TrimSpace(input))
	return lower == "b" || lower == "back"
}

func readLine(reader *bufio.Reader, prompt string) (string, bool) {
	fmt.Print(prompt)
	text, _ := reader.ReadString('\n')
	trimmed := strings.TrimSpace(text)
	if isBackCommand(trimmed) {
		fmt.Println("Returning to main menu...")
		return "", false
	}
	return trimmed, true
}

func statusLabel(borrowed bool) string {
	if borrowed {
		return "Borrowed"
	}
	return "Available"
}

func printBook(b Book) {
	fmt.Printf("Book ID: %s | Title: %s | Author: %s | Status: %s\n",
		b.ID, b.Title, b.Author, statusLabel(b.IsBorrowed))
}

func findBookByID(books []Book, id string) int {
	for i, b := range books {
		if strings.EqualFold(b.ID, id) {
			return i
		}
	}
	return -1
}

func addBook(reader *bufio.Reader, books *[]Book) {
	id, ok := readLine(reader, "Enter Book ID (or 'b' to go back): ")
	if !ok {
		return
	}
	if id == "" {
		fmt.Println("Book ID cannot be empty.")
		return
	}
	if findBookByID(*books, id) != -1 {
		fmt.Println("Error: A book with that ID already exists.")
		return
	}

	title, ok := readLine(reader, "Enter Book Title (or 'b' to go back): ")
	if !ok {
		return
	}
	if title == "" {
		fmt.Println("Book title cannot be empty.")
		return
	}

	author, ok := readLine(reader, "Enter Book Author (or 'b' to go back): ")
	if !ok {
		return
	}
	if author == "" {
		fmt.Println("Book author cannot be empty.")
		return
	}

	*books = append(*books, Book{
		ID:         id,
		Title:      title,
		Author:     author,
		IsBorrowed: false,
	})
	fmt.Println("Book added successfully.")
}

func displayBooks(books []Book) {
	if len(books) == 0 {
		fmt.Println("No books registered in the library.")
		return
	}
	fmt.Println("\n--- Registered Books ---")
	for _, b := range books {
		printBook(b)
	}
}

func searchBook(reader *bufio.Reader, books []Book) {
	if len(books) == 0 {
		fmt.Println("No books registered in the library.")
		return
	}

	query, ok := readLine(reader, "Enter Book ID or Title to search (or 'b' to go back): ")
	if !ok {
		return
	}
	if query == "" {
		fmt.Println("Search query cannot be empty.")
		return
	}

	lowerQuery := strings.ToLower(query)
	found := false
	for _, b := range books {
		if strings.EqualFold(b.ID, query) || strings.Contains(strings.ToLower(b.Title), lowerQuery) {
			printBook(b)
			found = true
		}
	}
	if !found {
		fmt.Println("Book not found.")
	}
}

func borrowBook(reader *bufio.Reader, books []Book) {
	if len(books) == 0 {
		fmt.Println("No books available in the library.")
		return
	}

	id, ok := readLine(reader, "Enter Book ID to borrow (or 'b' to go back): ")
	if !ok {
		return
	}
	idx := findBookByID(books, id)
	if idx == -1 {
		fmt.Println("Book not found.")
		return
	}
	if books[idx].IsBorrowed {
		fmt.Printf("Cannot borrow: Book ID %s is already Borrowed.\n", books[idx].ID)
		return
	}

	books[idx].IsBorrowed = true
	fmt.Println("\nBook successfully borrowed!")
	fmt.Printf("Book ID: %s\nStatus: %s\n", books[idx].ID, statusLabel(books[idx].IsBorrowed))
}

func returnBook(reader *bufio.Reader, books []Book) {
	if len(books) == 0 {
		fmt.Println("No books registered in the library.")
		return
	}

	id, ok := readLine(reader, "Enter Book ID to return (or 'b' to go back): ")
	if !ok {
		return
	}
	idx := findBookByID(books, id)
	if idx == -1 {
		fmt.Println("Book not found.")
		return
	}
	if !books[idx].IsBorrowed {
		fmt.Printf("Cannot return: Book ID %s is already Available.\n", books[idx].ID)
		return
	}

	books[idx].IsBorrowed = false
	fmt.Println("\nBook successfully returned!")
	fmt.Printf("Book ID: %s\nStatus: %s\n", books[idx].ID, statusLabel(books[idx].IsBorrowed))
}

func showBookCounts(books []Book) {
	total := len(books)
	borrowed := 0
	for _, b := range books {
		if b.IsBorrowed {
			borrowed++
		}
	}
	available := total - borrowed

	fmt.Println("\n--- Book Count Summary ---")
	fmt.Printf("Total Books     : %d\n", total)
	fmt.Printf("Available Books : %d\n", available)
	fmt.Printf("Borrowed Books  : %d\n", borrowed)
}

func main() {
	reader := bufio.NewReader(os.Stdin)
	var books []Book

	for {
		fmt.Println("\n================================")
		fmt.Println("    LIBRARY MANAGEMENT SYSTEM")
		fmt.Println("================================")
		fmt.Println("1. Add Book")
		fmt.Println("2. Display Books")
		fmt.Println("3. Search Book")
		fmt.Println("4. Borrow Book")
		fmt.Println("5. Return Book")
		fmt.Println("6. Book Count Summary")
		fmt.Println("7. Exit")
		fmt.Println("(Tip: type 'b' or 'back' at any prompt to return here)")

		choice, ok := readLine(reader, "Enter your choice: ")
		if !ok {
			continue
		}

		switch choice {
		case "1":
			addBook(reader, &books)
		case "2":
			displayBooks(books)
		case "3":
			searchBook(reader, books)
		case "4":
			borrowBook(reader, books)
		case "5":
			returnBook(reader, books)
		case "6":
			showBookCounts(books)
		case "7":
			fmt.Println("Exiting program.")
			return
		default:
			fmt.Println("Invalid choice. Enter 1 to 7.")
		}
	}
}

