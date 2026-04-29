from fastapi import APIRouter, HTTPException, Query
from typing import Optional
from ..services.database import products_container

router = APIRouter(prefix="/api/products", tags=["products"])


@router.get("")
def get_products(
    category: Optional[str] = Query(None),
    search: Optional[str] = Query(None),
    limit: int = Query(20, le=50)
):
    try:
        if category:
            query = "SELECT * FROM c WHERE c.categoryId = @cat"
            params = [{"name": "@cat", "value": category}]
            items = list(products_container.query_items(
                query=query, parameters=params, enable_cross_partition_query=True
            ))
        elif search:
            query = "SELECT * FROM c WHERE CONTAINS(LOWER(c.name), LOWER(@search))"
            params = [{"name": "@search", "value": search}]
            items = list(products_container.query_items(
                query=query, parameters=params, enable_cross_partition_query=True
            ))
        else:
            query = f"SELECT TOP {limit} * FROM c"
            items = list(products_container.query_items(
                query=query, enable_cross_partition_query=True
            ))
        return {"products": items, "count": len(items)}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.get("/categories")
def get_categories():
    query = "SELECT DISTINCT c.categoryId, c.category FROM c"
    items = list(products_container.query_items(
        query=query, enable_cross_partition_query=True
    ))
    return {"categories": items}


@router.get("/{product_id}")
def get_product(product_id: str):
    try:
        query = "SELECT * FROM c WHERE c.id = @id"
        params = [{"name": "@id", "value": product_id}]
        items = list(products_container.query_items(
            query=query, parameters=params, enable_cross_partition_query=True
        ))
        if not items:
            raise HTTPException(status_code=404, detail="Product not found")
        return items[0]
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
