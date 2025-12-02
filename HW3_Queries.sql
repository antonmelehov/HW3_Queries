/*1. Write a query that will return for each year the most popular rental film among films released in one year.*/
with film_rentals as (
    select f.film_id, f.title, f.release_year, count(r.rental_id) as rental_count
    from film f
    join inventory i on i.film_id = f.film_id
    join rental r on r.inventory_id = i.inventory_id
    group by f.film_id, f.title, f.release_year
),
year_max as (
    selectrelease_year, max(rental_count) as max_rental_count
    from film_rentals
    group by release_year
)
select fr.release_year, fr.title, fr.rental_count
from film_rentals fr
join year_max ym on fr.release_year = ym.release_year and fr.rental_count = ym.max_rental_count
order by fr.release_year;


/*2. Write a query that will return the Top-5 actors who have appeared in Comedies more than anyone else.*/
select a.actor_id, a.first_name, a.last_name, count(*) as comedy_count
from actor a
join film_actor fa on fa.actor_id = a.actor_id
join film_category fc on fc.film_id = fa.film_id
join category c on c.category_id = fc.category_id
where c.name = 'Comedy'
group by a.actor_id, a.first_name, a.last_name
order by comedy_count desc
limit 5;


/*3. Write a query that will return the names of actors who have not starred in “Action” films.*/
select distinct(a.first_name)
from actor a
left join film_actor fa on fa.actor_id = a.actor_id
left join film_category fc on fc.film_id = fa.film_id
left join category c on c.category_id = fc.category_id and c.name = 'Action'
where c.category_id is null;


/*4. Write a query that will return the three most popular rental films by each genre.*/
with film_cat_rental as (
    select c.category_id, c.name as category_name, f.film_id, f.title, count(r.rental_id) as rental_count
    from category c
    join film_category fc on fc.category_id = c.category_id
    join film f on f.film_id = fc.film_id
    join inventory i on i.film_id = f.film_id
    join rental r on r.inventory_id = i.inventory_id
    group by c.category_id, c.name, f.film_id, f.title
)
select fcr.category_name, fcr.title, fcr.rental_count
from film_cat_rental fcr
where (
    select count(*)
    from film_cat_rental fcr2
    where fcr2.category_id = fcr.category_id and fcr2.rental_count  > fcr.rental_count
	) < 3
order by fcr.category_name, fcr.rental_count desc;


/*5. Calculate the number of films released each year and cumulative total by the number of films.*/
with films_per_year as (
	select release_year, count(film_id) as films_count
	from film
	group by release_year
)
select f1.release_year, f1.films_count, (
	select sum(f2.films_count)
	from films_per_year f2
	where f2.release_year <= f1.release_year
	) as cumulative_total
from films_per_year f1
order by f1.release_year;


/*6. Calculate a monthly statistic based on “rental_date” field from “Rental” table that for each month will show the percentage of “Animation” films from the total number of rentals.*/
with overall_rent_per_mounth as (
	select date_trunc('month', rental_date) as month, count(rental_id) as total_rentals
	from rental
	group by month
),
overall_animation_rent_per_mounth as (
	select date_trunc('month', rental_date) as month, count(rental_id) as animation_rentals
	from rental r
	join inventory i on i.inventory_id = r.inventory_id
	join film f on f.film_id = i.film_id
	join film_category fc on fc.film_id = f.film_id
	join category c on c.category_id = fc.category_id
	where c.name = 'Animation'
	group by month
)
select orpm.month, orpm.total_rentals, oarpm.animation_rentals, round((oarpm.animation_rentals * 100.0 / orpm.total_rentals), 2) as animation_percent
from overall_rent_per_mounth orpm
join overall_animation_rent_per_mounth oarpm on oarpm.month = orpm.month
order by orpm.month;


/*7. Write a query that will return the names of actors who have starred in “Action” films more than in “Drama” film.*/
with action_counts as (
    select a.actor_id, a.first_name, a.last_name, count(distinct fa.film_id) as action_films
    from actor a
    join film_actor fa on fa.actor_id = a.actor_id
    join film_category fc on fc.film_id = fa.film_id
    join category c on c.category_id = fc.category_id
    where c.name = 'Action'
    group by a.actor_id, a.first_name, a.last_name
),
drama_counts as (
    select a.actor_id, a.first_name, a.last_name, count(distinct fa.film_id) as drama_films
    from actor a
    join film_actor fa on fa.actor_id = a.actor_id
    join film_category fc on fc.film_id = fa.film_id
    join category c on c.category_id = fc.category_id
    where c.name = 'Drama'
    group by a.actor_id, a.first_name, a.last_name
)
select ac.first_name, ac.last_name
from action_counts ac
left join drama_counts dc on dc.actor_id = ac.actor_id
where ac.action_films > coalesce(dc.drama_films, 0);


/*8. Write a query that will return the top-5 customers who spent the most money watching Comedies.*/
select cu.customer_id, cu.first_name, cu.last_name, sum(p.amount) as total_comedy_spent
from payment p
join rental r on p.rental_id = r.rental_id
join inventory i on r.inventory_id = i.inventory_id
join film f on i.film_id = f.film_id
join film_category fc on f.film_id = fc.film_id
join category c on fc.category_id = c.category_id
join customer cu on cu.customer_id = p.customer_id
where c.name = 'Comedy'
group by cu.customer_id, cu.first_name, cu.last_name
order by total_comedy_spent desc
limit 5


/*9. In the “Address” table, in the “address” field, the last word indicates the "type" of a street: Street, Lane, Way, etc. Write a query that will return all "types" of streets and the number of addresses related to this "type".*/
select reverse(split_part(reverse(address), ' ', 1)) as street_type, count(*) as addresses_count
from address
group by street_type


/*10. Write a query that will return a list of movie ratings, indicate for each rating the total number of films with this rating, the top-3 categories by the number of films in this category and the number of films in this category with this rating.*/
with total_rating as (
    select rating, count(*) as total
    from film
    group by rating
), 
category_rating as (
    select f.rating, c.name as category_name, count(*) as films_in_cat
    from film f
    join film_category fc on fc.film_id = f.film_id
    join category c on c.category_id = fc.category_id
    group by f.rating, c.name
),
category_rating_ranked as (
    select cr.rating, cr.category_name, cr.films_in_cat,
        (
         select count(*)
         from category_rating cr2
         where cr2.rating = cr.rating
         and (cr2.films_in_cat > cr.films_in_cat or (cr2.films_in_cat = cr.films_in_cat and cr2.category_name < cr.category_name))
        ) as more_popular
    from category_rating cr
),
top3 as (
    select rating, category_name, films_in_cat, more_popular + 1 as rank
    from category_rating_ranked
    where more_popular < 3
)
select tr.rating, tr.total,
    max(case when t.rank = 1 then t.category_name || ': ' || t.films_in_cat end) as category1,
    max(case when t.rank = 2 then t.category_name || ': ' || t.films_in_cat end) as category2,
    max(case when t.rank = 3 then t.category_name || ': ' || t.films_in_cat end) as category3
from total_rating tr
left join top3 t on t.rating = tr.rating
group by tr.rating, tr.total
order by tr.total desc;


