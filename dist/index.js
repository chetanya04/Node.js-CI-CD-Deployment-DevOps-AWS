const express = require('express');
const app = express();
const port = 8000;

app.get('/', (req,res)=> res.json({message:"Api is running"}));

app.get('/health',(req,res)=> res.status(200).json({message:"Message is healthy"}))

app.listen(port,()=>{
    console.log(`Server is running ${port}`)
});