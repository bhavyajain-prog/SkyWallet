package com.skywallet.service;

import com.skywallet.model.Product;
import com.skywallet.repository.ProductRepo;
import lombok.Getter;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.web.server.ResponseStatusException;

import java.util.List;

@Getter
@Service
public class ProductService {

    private ProductRepo repository;

    @Autowired
    public void setRepository(ProductRepo repository) {
        this.repository = repository;
    }


    public Product getProductById(int prodId) {
        return repository.findById(prodId).orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND));
    }

    public void addProduct(Product prod) {
        repository.save(prod);
    }

    public void updateProduct(Product prod) {
        repository.save(prod);
    }

    public void deleteProduct(int prodId) {
        repository.deleteById(prodId);
    }

    public List<Product> getProducts() {
        return repository.findAll();
    }
}
