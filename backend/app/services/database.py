from azure.cosmos import CosmosClient
from dotenv import load_dotenv
import os

load_dotenv()

COSMOS_ENDPOINT = os.getenv("COSMOS_ENDPOINT")
COSMOS_KEY = os.getenv("COSMOS_KEY")
COSMOS_DATABASE = os.getenv("COSMOS_DATABASE")

client = CosmosClient(COSMOS_ENDPOINT, COSMOS_KEY)
database = client.get_database_client(COSMOS_DATABASE)

products_container = database.get_container_client("products")
users_container = database.get_container_client("users")
orders_container = database.get_container_client("orders")
carts_container = database.get_container_client("carts")
