from fastapi import APIRouter, HTTPException
from datetime import datetime, timezone
import uuid
from ..services.database import orders_container, carts_container
from ..models.schemas import CreateOrderRequest

router = APIRouter(prefix="/api/orders", tags=["orders"])


@router.post("")
def create_order(order: CreateOrderRequest):
    try:
        order_id = str(uuid.uuid4())
        now = datetime.now(timezone.utc).isoformat()

        new_order = {
            "id": order_id,
            "userId": order.userId,
            "items": [item.model_dump() for item in order.items],
            "totalAmount": order.totalAmount,
            "deliveryAddress": order.deliveryAddress,
            "status": "placed",
            "createdAt": now
        }
        orders_container.upsert_item(new_order)

        # Clear the user's cart
        query = "SELECT * FROM c WHERE c.userId = @uid"
        params = [{"name": "@uid", "value": order.userId}]
        carts = list(carts_container.query_items(
            query=query, parameters=params, enable_cross_partition_query=True
        ))
        if carts:
            cart = carts[0]
            cart["items"] = []
            cart["updatedAt"] = now
            carts_container.upsert_item(cart)

        return new_order
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.get("/user/{user_id}")
def get_user_orders(user_id: str):
    try:
        query = "SELECT * FROM c WHERE c.userId = @uid ORDER BY c.createdAt DESC"
        params = [{"name": "@uid", "value": user_id}]
        items = list(orders_container.query_items(
            query=query, parameters=params, enable_cross_partition_query=True
        ))
        return {"orders": items, "count": len(items)}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.get("/{order_id}")
def get_order(order_id: str):
    try:
        query = "SELECT * FROM c WHERE c.id = @id"
        params = [{"name": "@id", "value": order_id}]
        items = list(orders_container.query_items(
            query=query, parameters=params, enable_cross_partition_query=True
        ))
        if not items:
            raise HTTPException(status_code=404, detail="Order not found")
        return items[0]
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
