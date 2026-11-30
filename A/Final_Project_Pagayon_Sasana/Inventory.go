package main

import (
	"bufio"
	"fmt"
	"os"
	"strconv"
	"strings"
)

const lowStockThreshold = 5

type Product struct {
	ID       string
	Name     string
	Price    float64
	Quantity int
}

func (p Product) TotalValue() float64 {
	return p.Price * float64(p.Quantity)
}

func (p Product) IsLowStock() bool {
	return p.Quantity <= lowStockThreshold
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

func readPrice(reader *bufio.Reader, prompt string) (float64, bool) {
	for {
		raw, ok := readLine(reader, prompt)
		if !ok {
			return 0, false
		}
		val, err := strconv.ParseFloat(raw, 64)
		if err != nil || val < 0 {
			fmt.Println("Invalid price. Enter a non-negative number, or 'b' to go back.")
			continue
		}
		return val, true
	}
}

func readInt(reader *bufio.Reader, prompt string, allowNegative bool) (int, bool) {
	for {
		raw, ok := readLine(reader, prompt)
		if !ok {
			return 0, false
		}
		val, err := strconv.Atoi(raw)
		if err != nil || (!allowNegative && val < 0) {
			if allowNegative {
				fmt.Println("Invalid number. Enter a whole number (positive or negative to reduce stock), or 'b' to go back.")
			} else {
				fmt.Println("Invalid quantity. Enter a non-negative whole number, or 'b' to go back.")
			}
			continue
		}
		return val, true
	}
}

func findProductIndex(products []Product, id string) int {
	for i, p := range products {
		if strings.EqualFold(p.ID, id) {
			return i
		}
	}
	return -1
}

func printProductLine(p Product) {
	alert := ""
	if p.IsLowStock() {
		alert = fmt.Sprintf(" [LOW STOCK <= %d]", lowStockThreshold)
	}
	fmt.Printf("ID: %s | Name: %s | Price: %.2f | Qty: %d | Value: %.2f%s\n",
		p.ID, p.Name, p.Price, p.Quantity, p.TotalValue(), alert)
}

func addProduct(reader *bufio.Reader, products *[]Product) {
	id, ok := readLine(reader, "Enter Product ID (or 'b' to go back): ")
	if !ok {
		return
	}
	if id == "" {
		fmt.Println("Product ID cannot be empty.")
		return
	}
	if findProductIndex(*products, id) != -1 {
		fmt.Println("Error: A product with that ID already exists.")
		return
	}

	name, ok := readLine(reader, "Enter Product Name (or 'b' to go back): ")
	if !ok {
		return
	}
	if name == "" {
		fmt.Println("Product name cannot be empty.")
		return
	}

	price, ok := readPrice(reader, "Enter Unit Price (or 'b' to go back): ")
	if !ok {
		return
	}

	qty, ok := readInt(reader, "Enter Initial Quantity (or 'b' to go back): ", false)
	if !ok {
		return
	}

	p := Product{
		ID:       id,
		Name:     name,
		Price:    price,
		Quantity: qty,
	}
	*products = append(*products, p)

	fmt.Println("Product added successfully.")
	if p.IsLowStock() {
		fmt.Printf("Warning: '%s' has low stock (%d units left).\n", p.Name, p.Quantity)
	}
}

func displayInventory(products []Product) {
	if len(products) == 0 {
		fmt.Println("No products in inventory.")
		return
	}
	fmt.Println("\n--- Current Inventory ---")
	totalValue := 0.0
	for _, p := range products {
		printProductLine(p)
		totalValue += p.TotalValue()
	}
	fmt.Printf("Total Inventory Value: %.2f\n", totalValue)
}

func searchProduct(reader *bufio.Reader, products []Product) {
	if len(products) == 0 {
		fmt.Println("No products in inventory.")
		return
	}

	id, ok := readLine(reader, "Enter Product ID to search (or 'b' to go back): ")
	if !ok {
		return
	}
	idx := findProductIndex(products, id)
	if idx == -1 {
		fmt.Println("Product not found.")
		return
	}
	printProductLine(products[idx])
}

func updateStock(reader *bufio.Reader, products []Product) {
	if len(products) == 0 {
		fmt.Println("No products in inventory.")
		return
	}

	id, ok := readLine(reader, "Enter Product ID to update stock (or 'b' to go back): ")
	if !ok {
		return
	}
	idx := findProductIndex(products, id)
	if idx == -1 {
		fmt.Println("Product not found.")
		return
	}

	fmt.Printf("Current stock for %s (%s): %d\n", products[idx].Name, products[idx].ID, products[idx].Quantity)
	delta, ok := readInt(reader, "Enter quantity change (e.g., 10 to add, -4 to reduce, or 'b' to go back): ", true)
	if !ok {
		return
	}

	newQty := products[idx].Quantity + delta
	if newQty < 0 {
		fmt.Printf("Cannot reduce stock below 0. Available stock is %d.\n", products[idx].Quantity)
		return
	}

	products[idx].Quantity = newQty
	fmt.Printf("Stock updated. New quantity: %d | Product Value: %.2f\n",
		products[idx].Quantity, products[idx].TotalValue())
	if products[idx].IsLowStock() {
		fmt.Printf("Low Stock Alert: '%s' is at or below %d units (%d left).\n",
			products[idx].Name, lowStockThreshold, products[idx].Quantity)
	}
}

func showLowStockAlerts(products []Product) {
	if len(products) == 0 {
		fmt.Println("No products in inventory.")
		return
	}

	fmt.Printf("\n--- Low Stock Alert (Quantity <= %d) ---\n", lowStockThreshold)
	count := 0
	for _, p := range products {
		if p.IsLowStock() {
			printProductLine(p)
			count++
		}
	}
	if count == 0 {
		fmt.Println("All products have sufficient stock.")
	}
}

func showSummary(products []Product) {
	totalProducts := len(products)
	totalUnits := 0
	totalValue := 0.0
	lowStockCount := 0

	for _, p := range products {
		totalUnits += p.Quantity
		totalValue += p.TotalValue()
		if p.IsLowStock() {
			lowStockCount++
		}
	}

	fmt.Println("\n--- Inventory Summary ---")
	fmt.Printf("Total Product Lines : %d\n", totalProducts)
	fmt.Printf("Total Units in Stock: %d\n", totalUnits)
	fmt.Printf("Total Inventory Val.: %.2f\n", totalValue)
	fmt.Printf("Low-Stock Items     : %d\n", lowStockCount)
}

func main() {
	reader := bufio.NewReader(os.Stdin)
	var products []Product

	for {
		fmt.Println("\n================================")
		fmt.Println("   INVENTORY MANAGEMENT SYSTEM")
		fmt.Println("================================")
		fmt.Println("1. Add Product")
		fmt.Println("2. Display Inventory")
		fmt.Println("3. Search Product")
		fmt.Println("4. Update Stock")
		fmt.Println("5. Low Stock Alerts")
		fmt.Println("6. Inventory Summary")
		fmt.Println("7. Exit")
		fmt.Println("(Tip: type 'b' or 'back' at any prompt to return here)")

		choice, ok := readLine(reader, "Enter your choice: ")
		if !ok {
			continue
		}

		switch choice {
		case "1":
			addProduct(reader, &products)
		case "2":
			displayInventory(products)
		case "3":
			searchProduct(reader, products)
		case "4":
			updateStock(reader, products)
		case "5":
			showLowStockAlerts(products)
		case "6":
			showSummary(products)
		case "7":
			fmt.Println("Exiting program.")
			return
		default:
			fmt.Println("Invalid choice. Enter 1 to 7.")
		}
	}
}