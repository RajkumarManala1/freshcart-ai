from pydantic import BaseModel
from typing import Optional
from datetime import datetime


class Product(BaseModel):
    id: str
    name: str
    categoryId: str
    category: str
    price: float
    unit: str
    weight: str
    image: str
    description: str
    inStock: bool = True
    stockCount: int = 100
    brand: str = ""
    tags: list[str] = []
    nutrition: dict = {}


class CartItem(BaseModel):
    productId: str
    name: str
    price: float
    quantity: int
    image: str


class Cart(BaseModel):
    id: str
    userId: str
    items: list[CartItem] = []
    updatedAt: str = ""


class AddToCartRequest(BaseModel):
    productId: str
    name: str
    price: float
    quantity: int = 1
    image: str = ""


class OrderItem(BaseModel):
    productId: str
    name: str
    price: float
    quantity: int


class CreateOrderRequest(BaseModel):
    userId: str
    items: list[OrderItem]
    deliveryAddress: str
    totalAmount: float


class Order(BaseModel):
    id: str
    userId: str
    items: list[OrderItem]
    totalAmount: float
    status: str = "placed"
    deliveryAddress: str = ""
    createdAt: str = ""
