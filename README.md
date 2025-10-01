1. Copy the script that you need to an empty folder alongside with config.tf

2. Add your credentials as defaults inside config.tf file (so you don´t provide them as variables)

3. run terraform init -> then -> terraform plan

4. Add Information you need into <your_resource>.tf as defaults or provide them as variables 

5. run terraform apply

6. terraform destroy to delete the resources you ve created

X. (Optional) Add Outputs.tf specifying what you want to know after creating the resource
Y. (Optional) if you re on linux echo "alias tf=terraform" >> ~/.bashrc could save you alot of pain
