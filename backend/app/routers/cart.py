from fastapi import APIRouter, HTTPException
from datetime import datetime, timezone
from ..services.database import carts_container
from ..models.schemas import AddToCartRequest

router = APIRouter(prefix="/api/cart", tags=["cart"])


@router.get("/{user_id}")
def get_cart(user_id: str):
    try:
        query = "SELECT * FROM c WHERE c.userId = @uid"
        params = [{"name": "@uid", "value": user_id}]
        items = list(carts_container.query_items(
            query=query, parameters=params, enable_cross_partition_query=True
        ))
        if not items:
            return {"id": "", "userId": user_id, "items": []}
        return items[0]
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/{user_id}/add")
def add_to_cart(user_id: str, item: AddToCartRequest):
    try:
        query = "SELECT * FROM c WHERE c.userId = @uid"
        params = [{"name": "@uid", "value": user_id}]
        carts = list(carts_container.query_items(
            query=query, parameters=params, enable_cross_partition_query=True
        ))

        now = datetime.now(timezone.utc).isoformat()

        if carts:
            cart = carts[0]
            existing = next(
                (i for i in cart["items"] if i["productId"] == item.productId),
                None
            )
            if existing:
                existing["quantity"] += item.quantity
            else:
                cart["items"].append(item.model_dump())
            cart["updatedAt"] = now
            carts_container.upsert_item(cart)
            return cart
        else:
            new_cart = {
                "id": f"cart-{user_id}",
                "userId": user_id,
                "items": [item.model_dump()],
                "updatedAt": now
            }
            carts_container.upsert_item(new_cart)
            return new_cart
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.delete("/{user_id}/remove/{product_id}")
def remove_from_cart(user_id: str, product_id: str):
    try:
        query = "SELECT * FROM c WHERE c.userId = @uid"
        params = [{"name": "@uid", "value": user_id}]
        carts = list(carts_container.query_items(
            query=query, parameters=params, enable_cross_partition_query=True
        ))
        if not carts:
            raise HTTPException(status_code=404, detail="Cart not found")

        cart = carts[0]
        cart["items"] = [i for i in cart["items"] if i["productId"] != product_id]
        cart["updatedAt"] = datetime.now(timezone.utc).isoformat()
        carts_container.upsert_item(cart)
        return cart
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
